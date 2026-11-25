-- Push notifications (Firebase Cloud Messaging).
--
-- Every in-app notification is already a row in public.notifications (written
-- by public.notify()). This adds:
--   * push_tokens: one row per signed-in device, written by the app;
--   * a trigger that hands each new notification to the `send-push` Edge
--     Function, which sends it to the user's devices through FCM.
--
-- The trigger only fires once private.push_settings holds the function URL
-- and shared secret (see README "Push notifications"), so local databases
-- without Firebase keep working exactly as before.

create extension if not exists pg_net with schema extensions;

-- ------------------------------------------------------------ tokens ---------
create table public.push_tokens (
  token      text primary key,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  platform   text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);
create index push_tokens_user_idx on public.push_tokens (user_id);

alter table public.push_tokens enable row level security;

-- A device belongs to whoever signed in on it last, so a token may move
-- between users (shared family phone). Users only ever see their own rows.
create policy "push_tokens: own read" on public.push_tokens
  for select to authenticated using (user_id = auth.uid());
create policy "push_tokens: own delete" on public.push_tokens
  for delete to authenticated using (user_id = auth.uid());

-- The app registers through this function rather than a plain upsert, so a
-- token last used by someone else can be taken over without letting users
-- write other people's rows.
create or replace function public.register_push_token(p_token text, p_platform text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if length(coalesce(p_token, '')) < 20 then
    raise exception 'invalid token' using errcode = '22023';
  end if;
  insert into public.push_tokens (token, user_id, platform, updated_at)
  values (p_token, auth.uid(), p_platform, now())
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform, updated_at = now();
end;
$$;

revoke all on function public.register_push_token(text, text) from public, anon;
grant execute on function public.register_push_token(text, text) to authenticated;

-- ------------------------------------------------------------ settings -------
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists private.push_settings (
  id           boolean primary key default true check (id), -- single row
  function_url text not null,  -- e.g. http://kong:8000/functions/v1/send-push
  secret       text not null   -- must equal the function's PUSH_WEBHOOK_SECRET
);

-- ------------------------------------------------------------ trigger --------
create or replace function private.push_new_notification()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  cfg private.push_settings;
begin
  select * into cfg from private.push_settings where id;
  if cfg is null then
    return new; -- push not configured on this database
  end if;
  if not exists (select 1 from public.push_tokens where user_id = new.user_id) then
    return new; -- no devices to send to
  end if;
  perform net.http_post(
    url := cfg.function_url,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-push-secret', cfg.secret),
    body := jsonb_build_object(
      'notification_id', new.id,
      'user_id', new.user_id,
      'kind', new.kind,
      'title', new.title,
      'body', new.body,
      'data', new.data
    )
  );
  return new;
end;
$$;

create trigger notifications_push
  after insert on public.notifications
  for each row execute function private.push_new_notification();
