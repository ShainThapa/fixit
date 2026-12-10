-- =============================================================================
-- P1 database checks: seed shape, RLS, protected columns, status machine,
-- onboarding. Run after migrations + seed. Every check raises on failure.
--
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f supabase/tests/p1_checks.sql
--
-- `act_as(email)` switches to the `authenticated` role with that user's id,
-- the same way PostgREST does for a signed-in request.
-- =============================================================================

create or replace function pg_temp.uid_of(p_email text) returns uuid
language sql as $$ select md5(p_email)::uuid $$;

create or replace function pg_temp.check(ok boolean, what text) returns void
language plpgsql as $$
begin
  if not coalesce(ok, false) then raise exception 'CHECK FAILED: %', what; end if;
  raise notice 'ok  %', what;
end $$;

-- Runs p_sql and passes if it raises (used for "must be rejected" checks).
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

-- Clear fixtures a previously failed run may have left behind, so reruns work.
delete from public.reviews where booking_id = '11111111-1111-4111-8111-111111111111';
delete from public.bookings where id = '11111111-1111-4111-8111-111111111111';
delete from public.study_sessions where id = '44444444-4444-4444-8444-444444444444';
delete from auth.users where id in ('22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333333');

-- ------------------------------------------------------------ seed shape -----
select pg_temp.check((select count(*) from public.categories) = 12, '12 categories');
select pg_temp.check(
  (select bool_and(n between 4 and 9) from (select count(*) n from public.services group by category_id) s),
  '4-9 services per category');
select pg_temp.check((select count(*) from public.localities) >= 130, 'named places in every district');
select pg_temp.check(
  (select bool_and(exists (select 1 from public.professional_skills k join public.professionals p on p.id = k.professional_id
                            where k.category_id = c.id and p.pro_type = 'fixit_team')) from public.categories c),
  'Fixit Team covers every trade');
select pg_temp.check((select count(*) from public.professionals
  where pro_type = 'independent' and verification_status = 'approved') = 12, '12 approved independent pros');
select pg_temp.check((select count(*) from public.professionals where verification_status = 'pending') = 3,
  '3 pending pros');
select pg_temp.check((select count(*) from public.professionals where pro_type = 'fixit_team') = 4,
  '4 Fixit Team pros');
select pg_temp.check((select count(*) from public.profiles where role = 'customer') = 5, '5 customers');
select pg_temp.check((select count(*) from public.addresses a join public.profiles p on p.id = a.user_id
  where p.role = 'customer') = 5, 'each customer has an address');
select pg_temp.check((select count(*) from public.staff_shifts) > 0, 'Fixit Team has shifts');
select pg_temp.check(not exists (
  select 1 from public.professionals p
  join public.professional_skills s on s.professional_id = p.id
  join public.categories c on c.id = s.category_id and c.slug = 'appliance_repair'
  join public.professional_areas pa on pa.professional_id = p.id
  join public.service_areas a on a.id = pa.area_id and a.district = 'bhaktapur'
  where p.pro_type = 'independent' and p.verification_status = 'approved'),
  'no independent appliance-repair pro in Bhaktapur (fallback demo)');
select pg_temp.check(exists (
  select 1 from public.professionals p
  join public.professional_skills s on s.professional_id = p.id
  join public.categories c on c.id = s.category_id and c.slug = 'appliance_repair'
  join public.professional_areas pa on pa.professional_id = p.id
  join public.service_areas a on a.id = pa.area_id and a.district = 'bhaktapur'
  where p.pro_type = 'fixit_team'),
  '...but a Fixit Team member covers it');

-- A booking to test with: demo customer, plumbing, offered to Hari (pending).
insert into public.bookings (id, customer_id, service_id, scheduled_start, scheduled_end,
                             estimated_min, estimated_max, area_id, landmark)
select '11111111-1111-4111-8111-111111111111', pg_temp.uid_of('demo.customer@fixit.test'), s.id,
       now() + interval '1 day', now() + interval '1 day 2 hours', s.price_min, s.price_max,
       a.area_id, a.landmark
from public.services s, public.addresses a
where s.name = 'Leaking tap' and a.user_id = pg_temp.uid_of('demo.customer@fixit.test');
insert into public.booking_addresses (booking_id, district, ward_tole, landmark)
values ('11111111-1111-4111-8111-111111111111', 'kathmandu', 'Ward 10, Shantinagar', 'Opposite Everest Bank');
insert into public.booking_request_offers (booking_id, professional_id, rank, expires_at)
values ('11111111-1111-4111-8111-111111111111', pg_temp.uid_of('hari.shrestha@fixit.test'), 1, now() + interval '15 minutes');
select pg_temp.check((select count(*) from public.booking_status_events
  where booking_id = '11111111-1111-4111-8111-111111111111') = 1, 'creation logged in status events');

-- --------------------------------------------------------------- anon --------
begin;
set local role anon;
select pg_temp.check((select count(*) from public.categories) = 12, 'anon can browse categories');
select pg_temp.check((select count(*) from public.profiles) = 0, 'anon sees no profiles');
select pg_temp.check((select count(*) from public.bookings) = 0, 'anon sees no bookings');
rollback;

-- ------------------------------------------------------------ customer -------
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', pg_temp.uid_of('demo.customer@fixit.test')::text, true);
select pg_temp.check((select count(*) from public.profiles where role = 'customer') = 1,
  'customer sees only their own customer profile');
select pg_temp.check((select count(*) from public.profiles where role = 'professional') = 16,
  'customer sees approved pros (12 independent + 4 team), not pending ones');
select pg_temp.check((select count(*) from public.addresses) = 1, 'customer sees only own address');
select pg_temp.check((select count(*) from public.bookings where id = '11111111-1111-4111-8111-111111111111') = 1, 'customer sees own booking');
select pg_temp.check(not exists (select 1 from public.bookings where customer_id <> auth.uid()),
  '...and no one else''s bookings');
select pg_temp.check((select count(*) from public.booking_addresses where booking_id = '11111111-1111-4111-8111-111111111111') = 1,
  'customer sees own booking address');
select pg_temp.check(not exists (select 1 from public.booking_addresses ba where not exists (
  select 1 from public.bookings b where b.id = ba.booking_id and b.customer_id = auth.uid())),
  '...and no one else''s addresses');
select pg_temp.check((select count(*) from public.verification_documents) = 0, 'customer cannot see documents');
select pg_temp.check((select count(*) from public.audit_logs) = 0, 'customer cannot read audit log');
select pg_temp.check_rejected(
  $$update public.profiles set role = 'admin' where id = auth.uid()$$, 'customer cannot make themselves admin');
select pg_temp.check_rejected(
  $$update public.profiles set status = 'active', role = 'super_admin' where id = auth.uid()$$,
  'customer cannot make themselves super admin');
update public.profiles set full_name = 'Aasha S.' where id = auth.uid();
select pg_temp.check((select full_name from public.profiles where id = auth.uid()) = 'Aasha S.',
  'customer can edit their own name');
select pg_temp.check_rejected(
  $$insert into public.bookings (customer_id, service_id, scheduled_start, scheduled_end, estimated_min,
      estimated_max, area_id, landmark) values (auth.uid(), 1, now(), now() + interval '1h', 1, 2, 1, 'x')$$,
  'customer cannot insert bookings directly (must use create_booking)');
update public.bookings set status = 'cancelled_by_customer' where id = '11111111-1111-4111-8111-111111111111';  -- no UPDATE policy: affects 0 rows
select pg_temp.check((select status from public.bookings where id = '11111111-1111-4111-8111-111111111111') = 'requested',
  'customer cannot update booking rows directly');
rollback;

-- ------------------------------------------- pro with a pending offer --------
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', pg_temp.uid_of('hari.shrestha@fixit.test')::text, true);
select pg_temp.check((select count(*) from public.bookings where id = '11111111-1111-4111-8111-111111111111') = 1, 'offered pro sees the booking');
select pg_temp.check((select landmark from public.bookings where id = '11111111-1111-4111-8111-111111111111') is not null, '...including area + landmark');
select pg_temp.check((select count(*) from public.booking_addresses where booking_id = '11111111-1111-4111-8111-111111111111') = 0,
  '...but NOT the exact address before accepting');
select pg_temp.check((select count(*) from public.profiles
  where id = pg_temp.uid_of('demo.customer@fixit.test')) = 1, '...and the customer''s name');
select pg_temp.check(not exists (select 1 from public.profiles p where p.role = 'customer'
  and not exists (select 1 from public.bookings b where b.customer_id = p.id)),
  '...but no customers outside their own bookings/offers');
select pg_temp.check_rejected(
  $$update public.professionals set verification_status = 'approved', rating_avg = 5 where id = auth.uid()$$,
  'pro cannot change own rating');
rollback;

-- ------------------------------------------------- status state machine ------
select pg_temp.check_rejected(
  $$update public.bookings set status = 'completed' where id = '11111111-1111-4111-8111-111111111111'$$,
  'requested -> completed is rejected');
update public.bookings set status = 'accepted', pro_id = pg_temp.uid_of('demo.pro@fixit.test')
 where id = '11111111-1111-4111-8111-111111111111';
update public.booking_request_offers set status = 'withdrawn'
 where booking_id = '11111111-1111-4111-8111-111111111111';
select pg_temp.check((select count(*) from public.booking_status_events
  where booking_id = '11111111-1111-4111-8111-111111111111' and to_status = 'accepted') = 1,
  'requested -> accepted is logged');
select pg_temp.check_rejected(
  $$update public.bookings set status = 'in_progress' where id = '11111111-1111-4111-8111-111111111111'$$,
  'accepted -> in_progress (skipping on_the_way/arrived) is rejected');
select pg_temp.check_rejected(
  $$insert into public.pro_locations (booking_id, professional_id, lat, lng)
    values ('11111111-1111-4111-8111-111111111111', md5('demo.pro@fixit.test')::uuid, 27.69, 85.34)$$,
  'location cannot be shared before on_the_way');
update public.bookings set status = 'on_the_way' where id = '11111111-1111-4111-8111-111111111111';
insert into public.pro_locations (booking_id, professional_id, lat, lng)
values ('11111111-1111-4111-8111-111111111111', pg_temp.uid_of('demo.pro@fixit.test'), 27.69, 85.34);
update public.bookings set status = 'arrived' where id = '11111111-1111-4111-8111-111111111111';
select pg_temp.check(not exists (select 1 from public.pro_locations
  where booking_id = '11111111-1111-4111-8111-111111111111'), 'location row deleted on arrival');

-- --------------------------------------------- assigned vs former offer ------
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', pg_temp.uid_of('demo.pro@fixit.test')::text, true);
select pg_temp.check((select count(*) from public.booking_addresses where booking_id = '11111111-1111-4111-8111-111111111111') = 1,
  'assigned pro sees exact address');
select set_config('request.jwt.claim.sub', pg_temp.uid_of('hari.shrestha@fixit.test')::text, true);
select pg_temp.check((select count(*) from public.bookings where id = '11111111-1111-4111-8111-111111111111') = 0,
  'pro whose offer ended no longer sees it');
rollback;

-- -------------------------------------------------------- pending pro --------
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', pg_temp.uid_of('nabin.poudel@fixit.test')::text, true);
select pg_temp.check((select count(*) from public.verification_documents) = 4, 'pending pro sees own documents');
select pg_temp.check_rejected(
  $$update public.professionals set verification_status = 'approved' where id = auth.uid()$$,
  'pending pro cannot approve themselves');
rollback;

-- -------------------------------------------------------------- admin --------
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', pg_temp.uid_of('demo.admin@fixit.test')::text, true);
select pg_temp.check((select count(*) from public.profiles) = 26,
  'admin sees every profile (2 staff + 15 pros + 4 team + 5 customers)');
select pg_temp.check((select count(*) from public.verification_documents) = 12, 'admin sees all documents');
update public.professionals set verification_status = 'approved'
 where id = pg_temp.uid_of('nabin.poudel@fixit.test');
select pg_temp.check_rejected(
  $$update public.profiles set role = 'super_admin' where id = auth.uid()$$,
  'admin cannot promote themselves (super admin only)');
rollback;

-- --------------------------------------------------- sign-up & onboarding ----
insert into auth.users (id, email, raw_user_meta_data)
values ('22222222-2222-4222-8222-222222222222', 'sneaky@fixit.test', '{"role": "admin"}');
select pg_temp.check((select role from public.profiles where id = '22222222-2222-4222-8222-222222222222') = 'customer',
  'sign-up metadata cannot create an admin');
insert into auth.users (id, email, raw_user_meta_data)
values ('33333333-3333-4333-8333-333333333333', 'newpro@fixit.test', '{"role": "professional"}');

begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', true);
select pg_temp.check_rejected(
  $$select public.complete_onboarding('admin', 'X Y', '+9779841234567', 'en', 'kathmandu', 1, 'Ward 1', 'Near temple')$$,
  'complete_onboarding refuses staff roles');
select pg_temp.check_rejected(
  $$select public.complete_onboarding('professional', 'Ok Name', '014412345', 'en', 'kathmandu', 1, 'Ward 1', 'Near temple')$$,
  'complete_onboarding refuses a landline number');
select public.complete_onboarding('professional', 'Naya Pro', '+9779841234567', 'ne',
                                  'kathmandu', 1, 'Ward 1', 'Near Pashupati gate');
select pg_temp.check((select role = 'professional' and onboarded_at is not null and language = 'ne'
  from public.profiles where id = auth.uid()), 'onboarding saves role, language and onboarded_at');
select pg_temp.check((select verification_status = 'draft' from public.professionals where id = auth.uid()),
  'new pro starts as draft');
select pg_temp.check((select count(*) from public.addresses where is_default) = 1, 'default address saved');
update public.professionals set verification_status = 'pending' where id = auth.uid();
select pg_temp.check((select verification_status = 'pending' from public.professionals where id = auth.uid()),
  'pro can submit for review (draft -> pending)');
select pg_temp.check_rejected(
  $$select public.complete_onboarding('customer', 'Again', '+9779841234567', 'en', 'kathmandu', 1, 'Ward 1', 'Near temple')$$,
  'onboarding cannot run twice');
rollback;

-- ------------------------------------------------------------ storage --------
select pg_temp.check(storage.foldername('abc/def/file.jpg') = array['abc', 'def'], 'storage path helper');

-- ---------------------------------------------------------------- SUS --------
insert into public.study_sessions (id, participant_code) values ('44444444-4444-4444-8444-444444444444', 'P01');
insert into public.study_sus_responses (session_id, answers) values
  ('44444444-4444-4444-8444-444444444444', array[5,1,5,1,5,1,5,1,5,1]);
select pg_temp.check((select score from public.study_sus_responses
  where session_id = '44444444-4444-4444-8444-444444444444') = 100, 'SUS best case = 100');
update public.study_sus_responses set answers = array[3,3,3,3,3,3,3,3,3,3]
 where session_id = '44444444-4444-4444-8444-444444444444';
select pg_temp.check((select score from public.study_sus_responses
  where session_id = '44444444-4444-4444-8444-444444444444') = 50, 'SUS neutral = 50');
select pg_temp.check_rejected(
  $$insert into public.study_sessions (participant_code) values ('Ram Thapa')$$,
  'participant code must be anonymous (P01 style)');

-- ------------------------------------------------------------- reviews -------
insert into public.reviews (booking_id, direction, reviewer_id, reviewee_id, rating)
values ('11111111-1111-4111-8111-111111111111', 'customer_to_pro',
        pg_temp.uid_of('demo.customer@fixit.test'), pg_temp.uid_of('demo.pro@fixit.test'), 5);
select pg_temp.check((select not verified from public.reviews where booking_id = '11111111-1111-4111-8111-111111111111'), 'review on an unfinished booking is not verified');

select pg_temp.check(not exists (
  select 1 from pg_tables where schemaname = 'public' and not rowsecurity), 'RLS enabled on every public table');

-- Leave the database as the seed left it (only remove the fixtures this file made).
delete from public.reviews where booking_id = '11111111-1111-4111-8111-111111111111';
delete from public.study_sessions where id = '44444444-4444-4444-8444-444444444444';
delete from public.bookings where id = '11111111-1111-4111-8111-111111111111';
delete from auth.users where id in ('22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333333');
\echo 'All P1 database checks passed.'
