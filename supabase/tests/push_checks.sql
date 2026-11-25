-- =============================================================================
-- Push notification checks: token registration, RLS, and the notify trigger.
-- Everything runs inside transactions that roll back, so no data is left.
--
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f supabase/tests/push_checks.sql
-- =============================================================================

create or replace function pg_temp.uid_of(p_email text) returns uuid
language sql as $$ select md5(p_email)::uuid $$;

create or replace function pg_temp.check(ok boolean, what text) returns void
language plpgsql as $$
begin
  if not coalesce(ok, false) then raise exception 'CHECK FAILED: %', what; end if;
  raise notice 'ok  %', what;
end $$;

create or replace function pg_temp.check_rejected(p_sql text, what text) returns void
language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    raise notice 'ok  % (rejected: %)', what, sqlerrm;
    return;
  end;
  raise exception 'CHECK FAILED (was allowed): %', what;
end $$;

grant execute on all functions in schema pg_temp to authenticated, anon;

-- ---------------------------------------------------------------- tokens ----
begin;
set local role anon;
select pg_temp.check_rejected(
  $$select public.register_push_token('anon-token-aaaaaaaaaaaaaaaa', 'android')$$,
  'signed-out users cannot register a push token');
rollback;

begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', pg_temp.uid_of('demo.customer@fixit.test')::text, true);
select public.register_push_token('shared-phone-token-aaaaaaaaaaaa', 'android');
select pg_temp.check(
  (select count(*) from public.push_tokens where token = 'shared-phone-token-aaaaaaaaaaaa') = 1,
  'customer registers a device token');
select public.register_push_token('shared-phone-token-aaaaaaaaaaaa', 'android');
select pg_temp.check(
  (select count(*) from public.push_tokens where token = 'shared-phone-token-aaaaaaaaaaaa') = 1,
  'registering the same token twice keeps one row');
select pg_temp.check_rejected(
  $$insert into public.push_tokens (token, user_id, platform)
    values ('direct-insert-token-aaaaaaaaaa', md5('demo.pro@fixit.test')::uuid, 'android')$$,
  'tokens cannot be written directly (only through register_push_token)');
select pg_temp.check_rejected(
  $$select public.register_push_token('short', 'android')$$,
  'too-short tokens are rejected');

-- The pro signs in on the same phone: the token moves to them.
select set_config('request.jwt.claim.sub', pg_temp.uid_of('demo.pro@fixit.test')::text, true);
select public.register_push_token('shared-phone-token-aaaaaaaaaaaa', 'android');
select pg_temp.check(
  (select user_id from public.push_tokens where token = 'shared-phone-token-aaaaaaaaaaaa')
    = pg_temp.uid_of('demo.pro@fixit.test'),
  'a token moves to whoever signed in on the device last');

-- And the customer can no longer see it.
select set_config('request.jwt.claim.sub', pg_temp.uid_of('demo.customer@fixit.test')::text, true);
select pg_temp.check(
  (select count(*) from public.push_tokens) = 0,
  'users only see their own tokens');
select pg_temp.check_rejected(
  $$select * from private.push_settings$$,
  'app users cannot read the push settings (secret)');
rollback;

-- ---------------------------------------------------------------- trigger ---
begin;
insert into public.push_tokens (token, user_id, platform)
values ('trigger-test-token-aaaaaaaaaaaa', pg_temp.uid_of('demo.customer@fixit.test'), 'android');
delete from private.push_settings;

create temp table q0 as select count(*) as n from net.http_request_queue;
select public.notify(pg_temp.uid_of('demo.customer@fixit.test'), 'booking_test', 'Test', 'No push configured');
select pg_temp.check(
  (select count(*) from net.http_request_queue) = (select n from q0),
  'without push settings, notify() sends nothing');

insert into private.push_settings (function_url, secret) values ('http://127.0.0.1:9/send-push', 'test-secret');
select public.notify(pg_temp.uid_of('demo.customer@fixit.test'), 'booking_test', 'Test', 'Push configured');
select pg_temp.check(
  (select count(*) from net.http_request_queue) = (select n from q0) + 1,
  'with push settings, notify() queues one push request');
select public.notify(pg_temp.uid_of('demo.pro@fixit.test'), 'booking_test', 'Test', 'Pro has no device here');
select pg_temp.check(
  (select count(*) from net.http_request_queue) = (select n from q0) + 1,
  'users without devices are skipped');
rollback;
