-- =============================================================================
-- User-study kit tables, and complete_onboarding().
-- =============================================================================

create table public.study_sessions (
  id               uuid primary key default gen_random_uuid(),
  participant_code text not null check (participant_code ~ '^P[0-9]{2,3}$'),  -- no names
  device           text,
  app_version      text,
  facilitator_id   uuid references public.profiles (id),
  started_at       timestamptz not null default now(),
  ended_at         timestamptz
);
create index study_sessions_code_idx on public.study_sessions (participant_code);

create table public.study_task_results (
  id          uuid primary key default gen_random_uuid(),
  session_id  uuid not null references public.study_sessions (id) on delete cascade,
  task_key    text not null,   -- book_plumber, claim_warranty, set_availability, accept_complete
  started_at  timestamptz not null,
  ended_at    timestamptz,
  outcome     text check (outcome in ('success', 'fail', 'assisted')),
  error_count int not null default 0,
  tap_count   int not null default 0,
  unique (session_id, task_key)
);

-- Standard SUS: 10 items, 1-5. Score = ((sum of odd-1) + (sum of 5-even)) * 2.5
create table public.study_sus_responses (
  session_id uuid primary key references public.study_sessions (id) on delete cascade,
  answers    smallint[] not null check (
               array_length(answers, 1) = 10
               and 1 <= all (answers) and 5 >= all (answers)),
  score      numeric(5, 2) generated always as ((
               (answers[1] - 1) + (5 - answers[2]) + (answers[3] - 1) + (5 - answers[4])
             + (answers[5] - 1) + (5 - answers[6]) + (answers[7] - 1) + (5 - answers[8])
             + (answers[9] - 1) + (5 - answers[10])) * 2.5) stored,
  created_at timestamptz not null default now()
);

create table public.study_feedback (
  session_id     uuid primary key references public.study_sessions (id) on delete cascade,
  liked          text,
  confusing      text,
  would_use      text,
  created_at     timestamptz not null default now()
);

-- ---------------------------------------------------- complete_onboarding ----
-- Called once from the profile-setup screen. Saves the profile, the first
-- address and (for professionals) a draft professionals row, all in one
-- transaction. Only 'customer' or 'professional' can be self-selected.
create or replace function public.complete_onboarding(
  p_role      public.user_role,
  p_full_name text,
  p_phone     text,
  p_language  text,
  p_district  public.district,
  p_area_id   int,
  p_ward_tole text,
  p_landmark  text,
  p_lat       double precision default null,
  p_lng       double precision default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  current_profile public.profiles;
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if p_role not in ('customer', 'professional') then
    raise exception 'Role must be customer or professional' using errcode = '22023';
  end if;
  if char_length(trim(p_full_name)) < 2 then
    raise exception 'Name is required' using errcode = '22023';
  end if;

  select * into current_profile from public.profiles where id = uid for update;
  if current_profile.onboarded_at is not null then
    raise exception 'Profile already set up' using errcode = '22023';
  end if;

  -- Trusted change of role/onboarded_at (see protect_profile_columns).
  perform set_config('app.bypass_protect', 'on', true);
  update public.profiles
     set role = p_role,
         full_name = trim(p_full_name),
         phone = p_phone,
         language = p_language,
         onboarded_at = now()
   where id = uid;
  perform set_config('app.bypass_protect', 'off', true);

  insert into public.addresses (user_id, label, district, area_id, ward_tole, landmark, lat, lng, is_default)
  values (uid, 'Home', p_district, p_area_id, trim(p_ward_tole), trim(p_landmark), p_lat, p_lng, true);

  if p_role = 'professional' then
    insert into public.professionals (id, base_area_id)
    values (uid, p_area_id)
    on conflict (id) do nothing;
    if p_area_id is not null then
      insert into public.professional_areas (professional_id, area_id)
      values (uid, p_area_id)
      on conflict do nothing;
    end if;
  end if;
end;
$$;

revoke execute on function public.complete_onboarding from anon;
