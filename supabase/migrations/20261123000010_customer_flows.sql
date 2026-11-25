-- =============================================================================
-- Customer flows: slot calculation, booking, Fixit Team fallback, cancel /
-- reschedule, reviews, warranty claims, household history, store orders,
-- reward vouchers, chat set-up, notifications and account deletion.
--
-- Every multi-step write is a SECURITY DEFINER function, so the client can
-- never skip a check by talking to the tables directly (they have no client
-- INSERT/UPDATE policies, see 20261122000008_rls.sql).
-- =============================================================================

-- ------------------------------------------------------- extra columns -------
alter table public.profiles
  add column preferred_payment public.payment_method not null default 'cash',
  add column notification_prefs jsonb not null
    default '{"bookings": true, "warranty": true, "promotions": true}';

alter table public.bookings
  add column discount   int not null default 0 check (discount >= 0),
  add column voucher_id uuid;

alter table public.orders
  add column delivery_fee int not null default 0 check (delivery_fee >= 0),
  add column voucher_id   uuid,
  add column delivered_at timestamptz;

-- ------------------------------------------------------- reward vouchers -----
-- Points are spent on vouchers (fixed NPR off a booking or a store order).
create table public.reward_catalog (
  id          serial primary key,
  kind        text not null check (kind in ('booking', 'store')),
  title       text not null,
  title_ne    text,
  description text,
  description_ne text,
  value       int not null check (value > 0),          -- NPR off
  points_cost int not null check (points_cost > 0),
  category_id int references public.categories (id),   -- null = any service
  min_tier    text check (min_tier in ('silver', 'gold')),
  active      boolean not null default true,
  sort_order  int not null default 0
);

create table public.user_vouchers (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  catalog_id  int not null references public.reward_catalog (id),
  code        text not null unique default 'FXV-' || upper(substr(md5(gen_random_uuid()::text), 1, 6)),
  kind        text not null,
  value       int not null,
  category_id int,
  redeemed_at timestamptz not null default now(),
  expires_at  timestamptz not null default now() + interval '90 days',
  used_at     timestamptz
);
create index user_vouchers_user_idx on public.user_vouchers (user_id, used_at);

alter table public.bookings
  add constraint bookings_voucher_fk foreign key (voucher_id) references public.user_vouchers (id);
alter table public.orders
  add constraint orders_voucher_fk foreign key (voucher_id) references public.user_vouchers (id);

-- "Water tank cleaning: last done 11 months ago" suggestions.
create table public.maintenance_rules (
  service_id      int primary key references public.services (id) on delete cascade,
  interval_months int not null check (interval_months between 1 and 60)
);

-- Help & FAQ (admin-managed content).
create table public.faqs (
  id          serial primary key,
  question    text not null,
  question_ne text,
  answer      text not null,
  answer_ne   text,
  sort_order  int not null default 0
);

alter table public.reward_catalog enable row level security;
alter table public.user_vouchers enable row level security;
alter table public.maintenance_rules enable row level security;
alter table public.faqs enable row level security;

create policy "reward_catalog: read" on public.reward_catalog for select to authenticated using (active);
create policy "reward_catalog: admin" on public.reward_catalog for all
  using (public.is_admin()) with check (public.is_admin());
create policy "user_vouchers: own" on public.user_vouchers for select using (user_id = auth.uid());
create policy "user_vouchers: admin" on public.user_vouchers for select using (public.is_admin());
create policy "maintenance_rules: read" on public.maintenance_rules for select using (true);
create policy "maintenance_rules: admin" on public.maintenance_rules for all
  using (public.is_admin()) with check (public.is_admin());
create policy "faqs: read" on public.faqs for select using (true);
create policy "faqs: admin" on public.faqs for all
  using (public.is_admin()) with check (public.is_admin());

-- ------------------------------------------------- notification prefs -------
-- notify() now respects the user's preferences. Booking updates always go
-- through; warranty reminders and promotions can be switched off.
create or replace function public.notify(
  p_user uuid, p_kind text, p_title text, p_body text, p_data jsonb default '{}'
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  prefs jsonb;
begin
  select notification_prefs into prefs from public.profiles where id = p_user;
  if p_kind like 'promo%' and coalesce((prefs ->> 'promotions')::boolean, true) = false then
    return;
  end if;
  if p_kind like 'warranty%' and coalesce((prefs ->> 'warranty')::boolean, true) = false then
    return;
  end if;
  insert into public.notifications (user_id, kind, title, body, data)
  values (p_user, p_kind, p_title, p_body, p_data);
end;
$$;

-- ------------------------------------------------------------ helpers --------
-- Straight-line distance in km between two points (haversine).
create or replace function public.distance_km(
  lat1 double precision, lng1 double precision, lat2 double precision, lng2 double precision
)
returns numeric
language sql
immutable
as $$
  select case when lat1 is null or lat2 is null then null else
    round((6371 * 2 * asin(sqrt(
      power(sin(radians(lat2 - lat1) / 2), 2)
      + cos(radians(lat1)) * cos(radians(lat2)) * power(sin(radians(lng2 - lng1) / 2), 2)
    )))::numeric, 1)
  end;
$$;

-- Is pro p_pro free for [p_start, p_end)? This is the slot calculation:
--   1. the window must sit inside one of their weekly availability ranges
--      (Fixit Team: inside a shift set by the admin), in Nepal time;
--   2. the day must not be a day off / holiday;
--   3. they must be under their max bookings for that day;
--   4. it must not overlap another job, including the travel buffer.
-- p_ignore lets a reschedule ignore the booking being moved.
create or replace function public.pro_is_free(
  p_pro uuid, p_start timestamptz, p_end timestamptz, p_ignore uuid default null
)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  pro public.professionals;
  local_start timestamp := p_start at time zone 'Asia/Kathmandu';
  local_end   timestamp := p_end at time zone 'Asia/Kathmandu';
  dow int := extract(dow from local_start);
  buffer interval;
  max_day int;
begin
  select * into pro from public.professionals where id = p_pro;
  if pro.id is null or pro.verification_status <> 'approved' then
    return false;
  end if;
  if local_start::date <> local_end::date then
    return false;     -- jobs never run past midnight
  end if;

  if pro.pro_type = 'fixit_team' then
    if not exists (
      select 1 from public.staff_shifts s
      where s.professional_id = p_pro and s.weekday = dow
        and s.start_time <= local_start::time and s.end_time >= local_end::time) then
      return false;
    end if;
    max_day := 8;
  else
    select max(r.max_bookings_day) into max_day
      from public.availability_rules r
     where r.professional_id = p_pro and r.weekday = dow
       and r.start_time <= local_start::time and r.end_time >= local_end::time;
    if max_day is null then
      return false;
    end if;
  end if;

  if exists (select 1 from public.availability_exceptions e
             where e.professional_id = p_pro and e.day = local_start::date) then
    return false;
  end if;

  -- Jobs already held that day (assigned, or offered and not yet answered).
  if (select count(*) from public.bookings b
       where b.id is distinct from p_ignore
         and (b.pro_id = p_pro
              or exists (select 1 from public.booking_request_offers o
                         where o.booking_id = b.id and o.professional_id = p_pro
                           and o.status = 'pending' and o.expires_at > now()))
         and b.status in ('requested', 'accepted', 'on_the_way', 'arrived', 'in_progress')
         and (b.scheduled_start at time zone 'Asia/Kathmandu')::date = local_start::date) >= max_day then
    return false;
  end if;

  buffer := make_interval(mins => pro.travel_buffer_min);
  return not exists (
    select 1 from public.bookings b
    where b.id is distinct from p_ignore
      and (b.pro_id = p_pro
           or exists (select 1 from public.booking_request_offers o
                      where o.booking_id = b.id and o.professional_id = p_pro
                        and o.status = 'pending' and o.expires_at > now()))
      and b.status in ('requested', 'accepted', 'on_the_way', 'arrived', 'in_progress')
      and b.scheduled_start < p_end + buffer
      and b.scheduled_end + buffer > p_start);
end;
$$;

-- Independent pros who can take this service, in this area, at this time,
-- ranked by distance, then rating, then acceptance rate.
create or replace function public.available_pros(
  p_service int, p_area int, p_start timestamptz, p_end timestamptz
)
returns table (
  id uuid, full_name text, avatar_url text, rating_avg numeric, rating_count int,
  jobs_completed int, experience_years int, acceptance_rate numeric,
  distance_km numeric, badges text[]
)
language sql
stable
security definer
set search_path = ''
as $$
  select p.id, pr.full_name, pr.avatar_url, p.rating_avg, p.rating_count, p.jobs_completed,
         p.experience_years, p.acceptance_rate,
         public.distance_km(ba.lat, ba.lng, a.lat, a.lng),
         coalesce((select array_agg(vb.badge::text order by vb.badge)
                     from public.verification_badges vb where vb.professional_id = p.id), '{}')
    from public.professionals p
    join public.profiles pr on pr.id = p.id and pr.status = 'active'
    join public.services s on s.id = p_service
    join public.service_areas a on a.id = p_area
    left join public.service_areas ba on ba.id = p.base_area_id
   where p.pro_type = 'independent'
     and p.verification_status = 'approved'
     and exists (select 1 from public.professional_skills k
                 where k.professional_id = p.id and k.category_id = s.category_id)
     and exists (select 1 from public.professional_areas pa
                 where pa.professional_id = p.id and pa.area_id = p_area)
     and public.pro_is_free(p.id, p_start, p_end)
   order by 9 nulls last, p.rating_avg desc, p.acceptance_rate desc;
$$;

-- Ranks on-shift Fixit Team staff by skill match, distance and today's
-- workload (fewest jobs first). Fixit Team covers the whole valley.
create or replace function public.suggest_fixit_team_member(
  p_service int, p_area int, p_start timestamptz, p_end timestamptz, p_exclude uuid default null
)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select p.id
    from public.professionals p
    join public.services s on s.id = p_service
    join public.service_areas a on a.id = p_area
    left join public.service_areas ba on ba.id = p.base_area_id
   where p.pro_type = 'fixit_team'
     and p.verification_status = 'approved'
     and p.id is distinct from p_exclude   -- e.g. the member who just flagged the job
     and exists (select 1 from public.professional_skills k
                 where k.professional_id = p.id and k.category_id = s.category_id)
     and public.pro_is_free(p.id, p_start, p_end)
   order by public.distance_km(ba.lat, ba.lng, a.lat, a.lng) nulls last,
            (select count(*) from public.bookings b
              where b.pro_id = p.id
                and (b.scheduled_start at time zone 'Asia/Kathmandu')::date
                    = (p_start at time zone 'Asia/Kathmandu')::date)
   limit 1;
$$;

-- The six 2-hour slots of a day, in Nepal time.
create or replace function public.day_slots(p_date date)
returns table (slot_start timestamptz, slot_end timestamptz)
language sql
immutable
as $$
  select (p_date + make_time(h, 0, 0)) at time zone 'Asia/Kathmandu',
         (p_date + make_time(h + 2, 0, 0)) at time zone 'Asia/Kathmandu'
    from unnest(array[8, 10, 12, 14, 16, 18]) as h;
$$;

-- Slots for a day with how many independent pros are free, and whether
-- Fixit Team can cover it. Slots starting within the next hour are skipped.
create or replace function public.get_available_slots(p_service int, p_area int, p_date date)
returns table (slot_start timestamptz, slot_end timestamptz, pro_count int, team_available boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select d.slot_start, d.slot_end,
         (select count(*)::int from public.available_pros(p_service, p_area, d.slot_start, d.slot_end)),
         public.suggest_fixit_team_member(p_service, p_area, d.slot_start, d.slot_end) is not null
    from public.day_slots(p_date) d
   where d.slot_start > now() + interval '1 hour'
   order by d.slot_start;
$$;

-- Earliest slot (next 7 days) that Fixit Team can cover, for the
-- "Fixit Team will handle it" card.
create or replace function public.earliest_team_slot(p_service int, p_area int, p_from timestamptz)
returns timestamptz
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  d date := (p_from at time zone 'Asia/Kathmandu')::date;
  s record;
begin
  for i in 0..6 loop
    for s in select * from public.day_slots(d + i) loop
      if s.slot_start >= p_from
         and public.suggest_fixit_team_member(p_service, p_area, s.slot_start, s.slot_end) is not null then
        return s.slot_start;
      end if;
    end loop;
  end loop;
  return null;
end;
$$;

-- ------------------------------------------------ dispatch / fallback --------
-- Writes the assignment and accepts the booking for a Fixit Team member.
create or replace function public.do_assign_team(
  p_booking uuid, p_pro uuid, p_auto boolean, p_actor uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  pro_name text;
begin
  select * into b from public.bookings where id = p_booking for update;
  insert into public.dispatch_assignments (booking_id, professional_id, assigned_by, auto, reason)
  values (p_booking, p_pro, p_actor, p_auto, coalesce(b.fallback_reason, 'no_availability'));
  update public.bookings set pro_id = p_pro, status = 'accepted' where id = p_booking;
  select full_name into pro_name from public.profiles where id = p_pro;
  perform public.notify(p_pro, 'job_assigned', 'New job assigned',
    'Booking ' || b.ref || ' has been assigned to you by Fixit dispatch.',
    jsonb_build_object('booking_id', p_booking));
end;
$$;

-- Hands a booking to Fixit Team so no customer is left unserved
-- (section 4.9). Auto-assigns when the auto_dispatch setting is on.
create or replace function public.fallback_to_fixit_team(p_booking uuid, p_reason public.fallback_reason)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  svc public.services;
  suggestion uuid;
begin
  select * into b from public.bookings where id = p_booking for update;
  select * into svc from public.services where id = b.service_id;

  update public.booking_request_offers set status = 'withdrawn'
   where booking_id = p_booking and status = 'pending';

  update public.bookings
     set fulfilment_type = 'fixit_team',
         fallback_reason = p_reason,
         pro_id = null,
         estimated_min = coalesce(svc.fixit_team_price, estimated_min),
         estimated_max = coalesce(svc.fixit_team_price, estimated_max),
         status = 'awaiting_dispatch'
   where id = p_booking;

  perform public.notify(b.customer_id, 'booking_fixit_team', 'Fixit Team is taking care of your booking',
    'A trained Fixit Team professional will come to your home for ' || b.ref || '.',
    jsonb_build_object('booking_id', p_booking));

  if coalesce((public.setting('auto_dispatch'))::text, 'false') = 'true' then
    suggestion := public.suggest_fixit_team_member(b.service_id, b.area_id, b.scheduled_start, b.scheduled_end, b.pro_id);
    if suggestion is not null then
      perform public.do_assign_team(p_booking, suggestion, true, null);
    end if;
  end if;
end;
$$;

-- Offers the booking to the next best independent pro who hasn't been asked
-- yet. When nobody is left, the booking falls back to Fixit Team.
create or replace function public.offer_next_pro(p_booking uuid, p_preferred uuid default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  next_pro uuid;
  next_rank int;
  expiry int := coalesce((public.setting('request_expiry_minutes'))::text::int, 15);
begin
  select * into b from public.bookings where id = p_booking for update;

  select ap.id into next_pro
    from public.available_pros(b.service_id, b.area_id, b.scheduled_start, b.scheduled_end) ap
   where not exists (select 1 from public.booking_request_offers o
                     where o.booking_id = p_booking and o.professional_id = ap.id)
   order by (ap.id = p_preferred) desc nulls last
   limit 1;

  if next_pro is null then
    perform public.fallback_to_fixit_team(p_booking,
      case when exists (select 1 from public.booking_request_offers where booking_id = p_booking)
           then 'all_rejected'::public.fallback_reason
           else 'no_availability'::public.fallback_reason end);
    return null;
  end if;

  select coalesce(max(rank), 0) + 1 into next_rank
    from public.booking_request_offers where booking_id = p_booking;
  insert into public.booking_request_offers (booking_id, professional_id, rank, expires_at)
  values (p_booking, next_pro, next_rank, now() + make_interval(mins => expiry));

  if b.status in ('rejected', 'expired') then
    update public.bookings set status = 'requested' where id = p_booking;
  end if;

  perform public.notify(next_pro, 'job_request', 'New job request',
    'Booking ' || b.ref || ' is waiting for your answer.',
    jsonb_build_object('booking_id', p_booking));
  return next_pro;
end;
$$;

-- ------------------------------------------------------- create_booking -------
create or replace function public.create_booking(
  p_service     int,
  p_address_id  uuid,
  p_start       timestamptz,
  p_asap        boolean,
  p_urgent      boolean,
  p_chips       text[],
  p_text        text,
  p_payment     public.payment_method,
  p_pro_id      uuid default null,     -- the customer's chosen pro
  p_use_team    boolean default false, -- accepted the "Fixit Team" card
  p_voucher_id  uuid default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  addr public.addresses;
  svc public.services;
  v public.user_vouchers;
  start_at timestamptz;
  end_at timestamptz;
  disc int := 0;
  new_id uuid;
  new_ref text;
  result public.bookings;
begin
  if uid is null or public.current_user_role() <> 'customer' then
    raise exception 'Only customers can book' using errcode = '42501';
  end if;
  -- Simple rate limit against accidental double taps and abuse.
  if (select count(*) from public.bookings
       where customer_id = uid and created_at > now() - interval '1 hour') >= 5 then
    raise exception 'Too many bookings in the last hour. Please try again later.' using errcode = '54000';
  end if;

  select * into addr from public.addresses where id = p_address_id and user_id = uid;
  if addr.id is null or addr.area_id is null then
    raise exception 'Choose one of your saved addresses' using errcode = '22023';
  end if;
  select * into svc from public.services where id = p_service and active;
  if svc.id is null then
    raise exception 'This service is not available' using errcode = '22023';
  end if;
  if char_length(coalesce(p_text, '')) > 1000 then
    raise exception 'Description is too long' using errcode = '22023';
  end if;

  if p_asap then
    -- Next quarter hour, at least an hour from now, for two hours.
    start_at := date_trunc('hour', now()) + interval '1 hour'
                + make_interval(mins => (ceil(extract(minute from now()) / 15.0) * 15)::int);
  else
    start_at := p_start;
    if start_at is null or start_at < now() + interval '30 minutes' then
      raise exception 'Pick a time at least 30 minutes from now' using errcode = '22023';
    end if;
    if start_at > now() + interval '30 days' then
      raise exception 'Bookings can be made up to 30 days ahead' using errcode = '22023';
    end if;
  end if;
  end_at := start_at + interval '2 hours';

  if p_voucher_id is not null then
    select * into v from public.user_vouchers
     where id = p_voucher_id and user_id = uid and used_at is null and expires_at > now()
       and kind = 'booking' for update;
    if v.id is null then
      raise exception 'This voucher can''t be used' using errcode = '22023';
    end if;
    if v.category_id is not null and v.category_id <> svc.category_id then
      raise exception 'This voucher is for a different service' using errcode = '22023';
    end if;
    disc := least(v.value, svc.price_min);
    update public.user_vouchers set used_at = now() where id = v.id;
  end if;

  insert into public.bookings (customer_id, service_id, urgent, asap, scheduled_start, scheduled_end,
                               problem_chips, problem_text, estimated_min, estimated_max,
                               payment_method, area_id, landmark, discount, voucher_id)
  values (uid, p_service, p_urgent or p_asap, p_asap, start_at, end_at,
          coalesce(p_chips, '{}'), nullif(trim(p_text), ''), svc.price_min, svc.price_max,
          p_payment, addr.area_id, addr.landmark, disc, v.id)
  returning id, ref into new_id, new_ref;

  insert into public.booking_addresses (booking_id, district, ward_tole, landmark, lat, lng)
  values (new_id, addr.district, addr.ward_tole, addr.landmark, addr.lat, addr.lng);

  perform public.notify(uid, 'booking_requested', 'Booking requested',
    'We are finding a professional for ' || new_ref || '.', jsonb_build_object('booking_id', new_id));

  if p_use_team then
    perform public.fallback_to_fixit_team(new_id, 'no_availability');
  else
    perform public.offer_next_pro(new_id, p_pro_id);
  end if;

  select * into result from public.bookings where id = new_id;
  return jsonb_build_object('id', result.id, 'ref', result.ref, 'status', result.status,
                            'fulfilment_type', result.fulfilment_type,
                            'scheduled_start', result.scheduled_start);
end;
$$;

-- ---------------------------------------------- cancel / reschedule ----------
create or replace function public.cancel_booking(p_booking uuid, p_reason text)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  fee int := 0;
begin
  select * into b from public.bookings where id = p_booking and customer_id = auth.uid() for update;
  if b.id is null then
    raise exception 'Booking not found' using errcode = '42501';
  end if;
  if not public.booking_transition_allowed(b.status, 'cancelled_by_customer') then
    raise exception 'This booking can no longer be cancelled' using errcode = '22023';
  end if;
  -- Free until a professional accepts; after that the admin-set fee applies.
  if b.status = 'accepted' then
    fee := coalesce((public.setting('cancellation_fee'))::text::int, 0);
  end if;

  update public.booking_request_offers set status = 'withdrawn'
   where booking_id = p_booking and status = 'pending';
  update public.bookings
     set status = 'cancelled_by_customer', cancel_reason = nullif(trim(p_reason), ''),
         cancellation_fee = fee
   where id = p_booking;
  -- Give back an unused voucher.
  if b.voucher_id is not null then
    update public.user_vouchers set used_at = null where id = b.voucher_id;
  end if;
  if fee > 0 then
    insert into public.payments (booking_id, payer_id, method, amount, status)
    values (p_booking, b.customer_id, b.payment_method, fee, 'pending');
  end if;
  if b.pro_id is not null then
    perform public.notify(b.pro_id, 'booking_cancelled', 'Booking cancelled',
      'The customer cancelled ' || b.ref || '.', jsonb_build_object('booking_id', p_booking));
  end if;
  return fee;
end;
$$;

create or replace function public.reschedule_booking(p_booking uuid, p_start timestamptz)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  new_end timestamptz := p_start + interval '2 hours';
begin
  select * into b from public.bookings where id = p_booking and customer_id = auth.uid() for update;
  if b.id is null then
    raise exception 'Booking not found' using errcode = '42501';
  end if;
  if b.status not in ('requested', 'awaiting_dispatch', 'accepted') then
    raise exception 'This booking can no longer be rescheduled' using errcode = '22023';
  end if;
  if p_start < now() + interval '30 minutes' or p_start > now() + interval '30 days' then
    raise exception 'Pick a time between 30 minutes and 30 days from now' using errcode = '22023';
  end if;
  if b.pro_id is not null and not public.pro_is_free(b.pro_id, p_start, new_end, p_booking) then
    raise exception 'Your professional is not free at that time. Pick another slot.' using errcode = '22023';
  end if;

  update public.bookings set scheduled_start = p_start, scheduled_end = new_end, asap = false
   where id = p_booking;
  insert into public.booking_status_events (booking_id, from_status, to_status, actor_id, note)
  values (p_booking, b.status, b.status, auth.uid(), 'rescheduled');
  if b.pro_id is not null then
    perform public.notify(b.pro_id, 'booking_rescheduled', 'Booking rescheduled',
      b.ref || ' has a new time.', jsonb_build_object('booking_id', p_booking));
  end if;
end;
$$;

-- "Report a problem": opens a dispute the admin resolves.
create or replace function public.report_problem(p_booking uuid, p_text text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
begin
  select * into b from public.bookings where id = p_booking and customer_id = auth.uid() for update;
  if b.id is null then
    raise exception 'Booking not found' using errcode = '42501';
  end if;
  if char_length(trim(coalesce(p_text, ''))) < 5 then
    raise exception 'Tell us a little more about the problem' using errcode = '22023';
  end if;
  if exists (select 1 from public.disputes where booking_id = p_booking and status <> 'resolved') then
    raise exception 'A report is already open for this booking' using errcode = '22023';
  end if;
  insert into public.disputes (booking_id, opened_by, customer_statement)
  values (p_booking, auth.uid(), trim(p_text));
  if public.booking_transition_allowed(b.status, 'disputed') then
    update public.bookings set status = 'disputed' where id = p_booking;
  end if;
end;
$$;

-- ------------------------------------------------------------ reviews --------
create or replace function public.submit_review(
  p_booking uuid, p_rating int, p_tags text[], p_body text
)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  pts int;
begin
  select * into b from public.bookings where id = p_booking and customer_id = auth.uid();
  if b.id is null or b.status not in ('completed', 'closed') then
    raise exception 'You can review a job once it is completed' using errcode = '22023';
  end if;
  if p_rating not between 1 and 5 then
    raise exception 'Rating must be 1 to 5' using errcode = '22023';
  end if;
  if exists (select 1 from public.reviews where booking_id = p_booking and direction = 'customer_to_pro') then
    raise exception 'You have already reviewed this job' using errcode = '22023';
  end if;
  insert into public.reviews (booking_id, direction, reviewer_id, reviewee_id, rating, tags, body)
  values (p_booking, 'customer_to_pro', auth.uid(), b.pro_id, p_rating,
          coalesce(p_tags, '{}'), nullif(trim(p_body), ''));
  select points into pts from public.reward_rules where key = 'verified_review';
  if coalesce(pts, 0) > 0 then
    insert into public.reward_ledger (user_id, points, reason, booking_id)
    values (auth.uid(), pts, 'verified_review', p_booking);
  end if;
  return coalesce(pts, 0);
end;
$$;

-- ---------------------------------------------------- warranty claims --------
create or replace function public.create_warranty_claim(
  p_record uuid, p_description text, p_photos text[], p_preferred_start timestamptz
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  r public.service_records;
  pro public.professionals;
  hours int := coalesce((public.setting('claim_response_hours'))::text::int, 24);
  new_id uuid;
begin
  select * into r from public.service_records where id = p_record and customer_id = auth.uid();
  if r.id is null then
    raise exception 'Record not found' using errcode = '42501';
  end if;
  if r.warranty_expires_at <= now() then
    raise exception 'The warranty on this record has expired' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(p_description, ''))) < 5 then
    raise exception 'Describe the issue (at least 5 characters)' using errcode = '22023';
  end if;
  if exists (select 1 from public.warranty_claims
             where record_id = p_record and status in ('submitted', 'accepted', 'revisit_scheduled', 'escalated')) then
    raise exception 'A claim is already open for this record' using errcode = '22023';
  end if;
  if p_preferred_start is not null and p_preferred_start < now() then
    raise exception 'Pick a revisit time in the future' using errcode = '22023';
  end if;

  select * into pro from public.professionals where id = r.professional_id;
  insert into public.warranty_claims (record_id, customer_id, professional_id, description,
                                      photo_paths, preferred_start, respond_by, status, escalated_at)
  values (p_record, auth.uid(), r.professional_id, trim(p_description), coalesce(p_photos, '{}'),
          p_preferred_start, now() + make_interval(hours => hours),
          -- A suspended pro can't answer: go straight to the admin.
          case when pro.verification_status = 'approved' then 'submitted'::public.claim_status
               else 'escalated'::public.claim_status end,
          case when pro.verification_status = 'approved' then null else now() end)
  returning id into new_id;

  perform public.notify(r.professional_id, 'warranty_claim', 'New warranty claim',
    'A customer claimed the warranty on invoice ' || r.invoice_no || '.',
    jsonb_build_object('claim_id', new_id, 'record_id', p_record));
  return new_id;
end;
$$;

-- Claims the pro didn't answer in time go to the admin queue. Called by the
-- admin console and the apps on load (and by pg_cron where available).
create or replace function public.escalate_overdue_claims()
returns int
language sql
security definer
set search_path = ''
as $$
  with esc as (
    update public.warranty_claims set status = 'escalated', escalated_at = now()
     where status = 'submitted' and respond_by < now()
    returning id)
  select count(*)::int from esc;
$$;

-- ------------------------------------------------- read models (json) --------
-- One call per screen keeps the client simple and avoids N+1 queries. All
-- filter on auth.uid(), so a customer only ever sees their own data.
create or replace function public.pro_card(p_pro uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p.id, 'full_name', pr.full_name, 'avatar_url', pr.avatar_url,
    'pro_type', p.pro_type, 'rating_avg', p.rating_avg, 'rating_count', p.rating_count,
    'jobs_completed', p.jobs_completed, 'experience_years', p.experience_years,
    'badges', coalesce((select jsonb_agg(jsonb_build_object('badge', vb.badge, 'checked_at', vb.checked_at,
                                                          'reference_no', vb.reference_no) order by vb.badge)
                          from public.verification_badges vb where vb.professional_id = p.id), '[]'))
    from public.professionals p join public.profiles pr on pr.id = p.id
   where p.id = p_pro;
$$;

create or replace function public.booking_json(b public.bookings)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', b.id, 'ref', b.ref, 'status', b.status, 'fulfilment_type', b.fulfilment_type,
    'fallback_reason', b.fallback_reason, 'urgent', b.urgent, 'asap', b.asap,
    'scheduled_start', b.scheduled_start, 'scheduled_end', b.scheduled_end,
    'problem_chips', b.problem_chips, 'problem_text', b.problem_text,
    'estimated_min', b.estimated_min, 'estimated_max', b.estimated_max, 'discount', b.discount,
    'payment_method', b.payment_method, 'cancel_reason', b.cancel_reason,
    'cancellation_fee', b.cancellation_fee, 'created_at', b.created_at,
    'service_id', s.id, 'service_name', s.name, 'service_name_ne', s.name_ne,
    'category_id', c.id, 'category_icon', c.icon, 'category_name', c.name, 'category_name_ne', c.name_ne,
    'area_id', b.area_id, 'area_name', a.name, 'area_name_ne', a.name_ne, 'landmark', b.landmark,
    'pro', case when b.pro_id is null then null else public.pro_card(b.pro_id) end,
    'record_id', (select r.id from public.service_records r where r.booking_id = b.id),
    'record_total', (select r.total from public.service_records r where r.booking_id = b.id),
    'warranty_expires_at', (select r.warranty_expires_at from public.service_records r where r.booking_id = b.id),
    'reviewed', exists (select 1 from public.reviews rv where rv.booking_id = b.id and rv.direction = 'customer_to_pro'),
    -- Call + chat on list cards (phone only while the job is live).
    'conversation_id', (select cv.id from public.conversations cv where cv.booking_id = b.id),
    'pro_phone', case when b.status in ('accepted', 'on_the_way', 'arrived', 'in_progress')
                      then (select phone from public.profiles where id = b.pro_id) end
  )
    from public.services s
    join public.categories c on c.id = s.category_id
    join public.service_areas a on a.id = b.area_id
   where s.id = b.service_id;
$$;

create or replace function public.my_bookings()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(public.booking_json(b) order by b.scheduled_start desc), '[]')
    from public.bookings b where b.customer_id = auth.uid();
$$;

create or replace function public.booking_detail(p_booking uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select public.booking_json(b) || jsonb_build_object(
    'address', (select to_jsonb(ba) - 'booking_id' from public.booking_addresses ba where ba.booking_id = b.id),
    'pro_phone', case when b.status in ('accepted', 'on_the_way', 'arrived', 'in_progress')
                      then (select phone from public.profiles where id = b.pro_id) end,
    'events', coalesce((select jsonb_agg(jsonb_build_object('to_status', e.to_status, 'from_status', e.from_status,
                                                          'note', e.note, 'created_at', e.created_at) order by e.created_at)
                          from public.booking_status_events e where e.booking_id = b.id), '[]'),
    'photos', coalesce((select jsonb_agg(p.storage_path) from public.booking_photos p where p.booking_id = b.id), '[]'),
    'location', (select jsonb_build_object('lat', l.lat, 'lng', l.lng, 'updated_at', l.updated_at)
                   from public.pro_locations l where l.booking_id = b.id),
    'conversation_id', (select c.id from public.conversations c where c.booking_id = b.id),
    'unread', (select count(*) from public.messages m join public.conversations c on c.id = m.conversation_id
                where c.booking_id = b.id and m.sender_id <> auth.uid() and m.read_at is null),
    'open_dispute', exists (select 1 from public.disputes d where d.booking_id = b.id and d.status <> 'resolved'),
    'area_lat', (select lat from public.service_areas where id = b.area_id),
    'area_lng', (select lng from public.service_areas where id = b.area_id)
  )
    from public.bookings b
   where b.id = p_booking and b.customer_id = auth.uid();
$$;

create or replace function public.record_json(r public.service_records)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', r.id, 'booking_id', r.booking_id, 'booking_ref', b.ref, 'invoice_no', r.invoice_no,
    'scope_chips', r.scope_chips, 'scope_text', r.scope_text,
    'labour_charge', r.labour_charge, 'visit_charge', r.visit_charge, 'parts_total', r.parts_total,
    'discount', r.discount, 'total', r.total, 'pro_notes', r.pro_notes,
    'warranty_days', r.warranty_days, 'warranty_expires_at', r.warranty_expires_at,
    'warranty_by_fixit', r.warranty_by_fixit, 'payment_method', r.payment_method,
    'completed_at', r.completed_at,
    'service_id', s.id, 'service_name', s.name, 'service_name_ne', s.name_ne,
    'category_id', c.id, 'category_icon', c.icon, 'category_name', c.name, 'category_name_ne', c.name_ne,
    'pro', public.pro_card(r.professional_id),
    'address', (select to_jsonb(ba) - 'booking_id' from public.booking_addresses ba where ba.booking_id = r.booking_id),
    'parts', coalesce((select jsonb_agg(jsonb_build_object('name', p.name, 'qty', p.qty, 'unit_price', p.unit_price))
                         from public.record_parts p where p.record_id = r.id), '[]'),
    'photos', coalesce((select jsonb_agg(jsonb_build_object('kind', ph.kind, 'path', ph.storage_path))
                          from public.record_photos ph where ph.record_id = r.id), '[]'),
    'claims', coalesce((select jsonb_agg(jsonb_build_object(
                          'id', w.id, 'status', w.status, 'description', w.description,
                          'preferred_start', w.preferred_start, 'reject_reason', w.reject_reason,
                          'respond_by', w.respond_by, 'created_at', w.created_at,
                          'updated_at', w.updated_at) order by w.created_at desc)
                         from public.warranty_claims w where w.record_id = r.id), '[]'),
    'reviewed', exists (select 1 from public.reviews rv where rv.booking_id = r.booking_id and rv.direction = 'customer_to_pro')
  )
    from public.bookings b
    join public.services s on s.id = r.service_id
    join public.categories c on c.id = s.category_id
   where b.id = r.booking_id;
$$;

create or replace function public.my_records()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(public.record_json(r) order by r.completed_at desc), '[]')
    from public.service_records r where r.customer_id = auth.uid();
$$;

-- Household history: spend per year, jobs per category and the next
-- suggested maintenance (from maintenance_rules).
create or replace function public.household_history()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'years', coalesce((select jsonb_agg(y order by y ->> 'year' desc) from (
        select jsonb_build_object('year', extract(year from r.completed_at)::int,
                                  'total', sum(r.total), 'jobs', count(*)) y
          from public.service_records r where r.customer_id = auth.uid()
         group by extract(year from r.completed_at)) t), '[]'),
    'categories', coalesce((select jsonb_agg(c order by (c ->> 'jobs')::int desc) from (
        select jsonb_build_object('category_id', c.id, 'name', c.name, 'name_ne', c.name_ne,
                                  'icon', c.icon, 'jobs', count(*), 'total', sum(r.total)) c
          from public.service_records r
          join public.services s on s.id = r.service_id
          join public.categories c on c.id = s.category_id
         where r.customer_id = auth.uid()
         group by c.id) t), '[]'),
    'suggestions', coalesce((select jsonb_agg(x order by (x ->> 'due_at')) from (
        select jsonb_build_object('service_id', s.id, 'service_name', s.name, 'service_name_ne', s.name_ne,
                                  'category_id', s.category_id, 'last_done', max(r.completed_at),
                                  'interval_months', m.interval_months,
                                  'due_at', max(r.completed_at) + make_interval(months => m.interval_months)) x
          from public.service_records r
          join public.maintenance_rules m on m.service_id = r.service_id
          join public.services s on s.id = r.service_id
         where r.customer_id = auth.uid()
         group by s.id, m.interval_months
        having max(r.completed_at) + make_interval(months => m.interval_months) < now() + interval '45 days') t), '[]')
  );
$$;

-- Full professional profile for the booking flow: bio, skills, verification
-- details (what was checked and when), recent reviews and warranty policy.
create or replace function public.pro_profile(p_pro uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select public.pro_card(p.id) || jsonb_build_object(
    'bio', p.bio, 'warranty_policy', p.warranty_policy, 'acceptance_rate', p.acceptance_rate,
    'verified_at', p.verified_at,
    'skills', coalesce((select jsonb_agg(jsonb_build_object('name', c.name, 'name_ne', c.name_ne, 'icon', c.icon))
                          from public.professional_skills k join public.categories c on c.id = k.category_id
                         where k.professional_id = p.id), '[]'),
    'areas', coalesce((select jsonb_agg(jsonb_build_object('name', a.name, 'name_ne', a.name_ne))
                         from public.professional_areas pa join public.service_areas a on a.id = pa.area_id
                        where pa.professional_id = p.id), '[]'),
    'reviews', coalesce((select jsonb_agg(x) from (
        select jsonb_build_object('rating', rv.rating, 'tags', rv.tags, 'body', rv.body,
                                  'created_at', rv.created_at, 'verified', rv.verified,
                                  'reviewer', split_part(pr.full_name, ' ', 1),
                                  'service_name', s.name, 'service_name_ne', s.name_ne) x
          from public.reviews rv
          join public.profiles pr on pr.id = rv.reviewer_id
          join public.bookings b on b.id = rv.booking_id
          join public.services s on s.id = b.service_id
         where rv.reviewee_id = p.id and rv.direction = 'customer_to_pro'
         order by rv.created_at desc limit 20) t), '[]')
  )
    from public.professionals p
   where p.id = p_pro and p.verification_status = 'approved';
$$;

-- Most-booked services in the last 90 days, with their average rating.
create or replace function public.popular_services(p_limit int default 6)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(x), '[]') from (
    select jsonb_build_object('id', s.id, 'category_id', s.category_id, 'name', s.name, 'name_ne', s.name_ne,
                              'price_min', s.price_min, 'price_max', s.price_max,
                              'default_warranty_days', s.default_warranty_days,
                              'quick_chips', s.quick_chips, 'icon', c.icon,
                              'bookings', count(b.id),
                              'rating', (select round(avg(rv.rating)::numeric, 1)
                                           from public.reviews rv join public.bookings b2 on b2.id = rv.booking_id
                                          where b2.service_id = s.id and rv.direction = 'customer_to_pro')) x
      from public.services s
      join public.categories c on c.id = s.category_id
      left join public.bookings b on b.service_id = s.id and b.created_at > now() - interval '90 days'
     where s.active and c.active
     group by s.id, c.icon
     order by count(b.id) desc, s.sort_order
     limit p_limit) t;
$$;

-- -------------------------------------------------------------- store --------
-- Prices, stock and discounts are all worked out here, never trusted from
-- the client. 1 reward point = NPR 1; points cover at most 20% of the items.
create or replace function public.place_order(
  p_items        jsonb,        -- [{"product_id": "...", "qty": 2}, ...]
  p_payment      public.payment_method,
  p_points       int default 0,
  p_promo        text default null,
  p_voucher_id   uuid default null,
  p_address_id   uuid default null,
  p_booking_id   uuid default null,
  p_payment_ref  text default null   -- mock provider reference for eSewa/Khalti
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  item jsonb;
  prod public.products;
  v_qty int;
  v_subtotal int := 0;
  promo public.promo_codes;
  v public.user_vouchers;
  disc int := 0;
  pts int := greatest(coalesce(p_points, 0), 0);
  balance int;
  fee int;
  free_above int := coalesce((public.setting('free_delivery_above'))::text::int, 2000);
  v_order_id uuid;
  v_order_ref text;
  v_total int;
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'Your cart is empty' using errcode = '22023';
  end if;
  if p_address_id is not null
     and not exists (select 1 from public.addresses where id = p_address_id and user_id = uid) then
    raise exception 'Choose one of your saved addresses' using errcode = '22023';
  end if;
  if p_booking_id is not null and not public.is_booking_customer(p_booking_id) then
    raise exception 'Booking not found' using errcode = '42501';
  end if;
  if p_payment <> 'cash' and coalesce(p_payment_ref, '') = '' then
    raise exception 'Online payment was not completed' using errcode = '22023';
  end if;

  -- Price every line and check stock (row locks stop overselling).
  for item in select * from jsonb_array_elements(p_items) loop
    v_qty := (item ->> 'qty')::int;
    select * into prod from public.products where id = (item ->> 'product_id')::uuid and active for update;
    if prod.id is null then
      raise exception 'A product in your cart is no longer available' using errcode = '22023';
    end if;
    if v_qty is null or v_qty < 1 or v_qty > 50 then
      raise exception 'Invalid quantity for %', prod.name using errcode = '22023';
    end if;
    if prod.stock < v_qty then
      raise exception 'Only % left of %', prod.stock, prod.name using errcode = '22023';
    end if;
    v_subtotal := v_subtotal + prod.price * v_qty;
  end loop;

  if p_promo is not null and trim(p_promo) <> '' then
    select * into promo from public.promo_codes
     where code = upper(trim(p_promo)) and active and (expires_at is null or expires_at > now())
       and (usage_limit is null or used_count < usage_limit) for update;
    if promo.code is null then
      raise exception 'This promo code is not valid' using errcode = '22023';
    end if;
    disc := case promo.kind when 'percent' then v_subtotal * promo.amount / 100 else promo.amount end;
    if promo.max_discount is not null then
      disc := least(disc, promo.max_discount);
    end if;
    update public.promo_codes set used_count = used_count + 1 where code = promo.code;
  end if;

  if p_voucher_id is not null then
    select * into v from public.user_vouchers
     where id = p_voucher_id and user_id = uid and used_at is null and expires_at > now()
       and kind = 'store' for update;
    if v.id is null then
      raise exception 'This voucher can''t be used' using errcode = '22023';
    end if;
    disc := disc + v.value;
    update public.user_vouchers set used_at = now() where id = v.id;
  end if;
  disc := least(disc, v_subtotal);

  if pts > 0 then
    select coalesce(sum(points), 0) into balance from public.reward_ledger where user_id = uid;
    if pts > balance then
      raise exception 'You only have % points', balance using errcode = '22023';
    end if;
    pts := least(pts, (v_subtotal - disc) / 5);   -- at most 20%
  end if;

  fee := case when v_subtotal >= free_above then 0
              else coalesce((public.setting('delivery_fee'))::text::int, 100) end;
  v_total := v_subtotal - disc - pts + fee;

  insert into public.orders (user_id, payment_method, subtotal, points_redeemed, discount, total,
                             delivery_fee, booking_id, promo_code, voucher_id, delivery_address_id)
  values (uid, p_payment, v_subtotal, pts, disc, v_total, fee, p_booking_id, promo.code, v.id, p_address_id)
  returning id, ref into v_order_id, v_order_ref;

  for item in select * from jsonb_array_elements(p_items) loop
    v_qty := (item ->> 'qty')::int;
    select * into prod from public.products where id = (item ->> 'product_id')::uuid;
    insert into public.order_items (order_id, product_id, name, qty, unit_price)
    values (v_order_id, prod.id, prod.name, v_qty, prod.price)
    on conflict (order_id, product_id) do update set qty = public.order_items.qty + excluded.qty;
    update public.products set stock = stock - v_qty where id = prod.id;
  end loop;

  if pts > 0 then
    insert into public.reward_ledger (user_id, points, reason) values (uid, -pts, 'store_redeem:' || v_order_ref);
  end if;

  insert into public.payments (order_id, payer_id, method, amount, status, provider_ref)
  values (v_order_id, uid, p_payment, v_total,
          case when p_payment = 'cash' then 'pending'::public.payment_status else 'succeeded'::public.payment_status end,
          p_payment_ref);

  perform public.notify(uid, 'order_placed', 'Order placed',
    'Order ' || v_order_ref || ' is confirmed. We will tell you when it is on the way.',
    jsonb_build_object('v_order_id', v_order_id));
  return jsonb_build_object('id', v_order_id, 'ref', v_order_ref, 'total', v_total);
end;
$$;

-- Customers may cancel an order until it is packed.
create or replace function public.cancel_order(p_order uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  o public.orders;
begin
  select * into o from public.orders where id = p_order and user_id = auth.uid() for update;
  if o.id is null then
    raise exception 'Order not found' using errcode = '42501';
  end if;
  if o.status <> 'placed' then
    raise exception 'This order is already being prepared and can''t be cancelled' using errcode = '22023';
  end if;
  update public.orders set status = 'cancelled' where id = p_order;
  update public.products p set stock = p.stock + i.qty
    from public.order_items i where i.order_id = p_order and i.product_id = p.id;
  if o.points_redeemed > 0 then
    insert into public.reward_ledger (user_id, points, reason) values (o.user_id, o.points_redeemed, 'store_refund:' || o.ref);
  end if;
  if o.voucher_id is not null then
    update public.user_vouchers set used_at = null where id = o.voucher_id;
  end if;
  update public.payments set status = case when status = 'succeeded' then 'refunded'::public.payment_status
                                           else 'failed'::public.payment_status end
   where order_id = p_order;
end;
$$;

-- Points for store purchases are earned on delivery (1 per NPR 100).
create or replace function public.on_order_status()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  per int;
  pts int;
begin
  if new.status is distinct from old.status then
    if new.status = 'delivered' then
      new.delivered_at := now();
      select per_amount, points into per, pts from public.reward_rules where key = 'store_purchase';
      if per is not null and new.total >= per then
        insert into public.reward_ledger (user_id, points, reason)
        values (new.user_id, (new.total / per) * pts, 'store_purchase:' || new.ref);
      end if;
    end if;
    perform public.notify(new.user_id, 'order_' || new.status, 'Order ' || new.ref,
      case new.status when 'packed' then 'Your order is packed.'
                      when 'out_for_delivery' then 'Your order is out for delivery.'
                      when 'delivered' then 'Your order was delivered.'
                      when 'cancelled' then 'Your order was cancelled.'
                      else 'Your order was updated.' end,
      jsonb_build_object('order_id', new.id));
  end if;
  return new;
end;
$$;
create trigger orders_status before update of status on public.orders
  for each row execute function public.on_order_status();

create or replace function public.my_orders()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(to_jsonb(o) || jsonb_build_object(
      'items', (select jsonb_agg(jsonb_build_object('product_id', i.product_id, 'name', i.name,
                                                    'qty', i.qty, 'unit_price', i.unit_price,
                                                    'image_path', p.image_path))
                  from public.order_items i join public.products p on p.id = i.product_id
                 where i.order_id = o.id),
      'booking_ref', (select ref from public.bookings where id = o.booking_id),
      'address', (select jsonb_build_object('ward_tole', a.ward_tole, 'landmark', a.landmark, 'district', a.district)
                    from public.addresses a where a.id = o.delivery_address_id)
    ) order by o.created_at desc), '[]')
    from public.orders o where o.user_id = auth.uid();
$$;

-- -------------------------------------------------------------- rewards ------
create or replace function public.redeem_voucher(p_catalog int)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  item public.reward_catalog;
  balance int;
  lifetime int;
  tier text;
  v public.user_vouchers;
begin
  select * into item from public.reward_catalog where id = p_catalog and active;
  if item.id is null then
    raise exception 'This reward is not available' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtext(uid::text));   -- no double spending
  select coalesce(sum(points), 0), coalesce(sum(points) filter (where points > 0), 0)
    into balance, lifetime from public.reward_ledger where user_id = uid;
  tier := case when lifetime >= (select points from public.reward_rules where key = 'tier_gold') then 'gold'
               when lifetime >= (select points from public.reward_rules where key = 'tier_silver') then 'silver'
               else 'bronze' end;
  if item.min_tier = 'gold' and tier <> 'gold' or item.min_tier = 'silver' and tier = 'bronze' then
    raise exception 'This reward needs % tier', initcap(item.min_tier) using errcode = '22023';
  end if;
  if balance < item.points_cost then
    raise exception 'You need % more points', item.points_cost - balance using errcode = '22023';
  end if;
  insert into public.user_vouchers (user_id, catalog_id, kind, value, category_id)
  values (uid, item.id, item.kind, item.value, item.category_id)
  returning * into v;
  insert into public.reward_ledger (user_id, points, reason)
  values (uid, -item.points_cost, 'voucher:' || item.id);
  return to_jsonb(v);
end;
$$;

-- ----------------------------------------------------- addresses / account ---
create or replace function public.set_default_address(p_address uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (select 1 from public.addresses where id = p_address and user_id = auth.uid()) then
    raise exception 'Address not found' using errcode = '42501';
  end if;
  update public.addresses set is_default = false where user_id = auth.uid() and is_default;
  update public.addresses set is_default = true where id = p_address;
end;
$$;

-- Soft delete + anonymisation (Nepal's Privacy Act 2018). History rows stay
-- (invoices are financial records) but no longer point to a real person.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if exists (select 1 from public.bookings where (customer_id = uid or pro_id = uid)
             and status in ('requested', 'awaiting_dispatch', 'accepted', 'on_the_way', 'arrived', 'in_progress')) then
    raise exception 'Finish or cancel your active bookings first' using errcode = '22023';
  end if;
  perform set_config('app.bypass_protect', 'on', true);
  update public.profiles
     set full_name = 'Deleted user', phone = null, avatar_url = null,
         status = 'deleted', deleted_at = now(), referral_code = null
   where id = uid;
  perform set_config('app.bypass_protect', 'off', true);
  update public.addresses set ward_tole = 'Removed', landmark = 'Removed', lat = null, lng = null,
                              label = 'Removed', is_default = false
   where user_id = uid;
  delete from public.notifications where user_id = uid;
  delete from public.cart_items where cart_id in (select id from public.carts where user_id = uid);
end;
$$;

-- ---------------------------------------------- chat + status notifications --
-- When a pro is assigned, open the booking's conversation. When the booking
-- ends, make it read-only. Status changes notify the customer.
create or replace function public.on_booking_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  pro_name text;
begin
  if new.pro_id is not null and new.pro_id is distinct from old.pro_id then
    insert into public.conversations (booking_id, customer_id, pro_id)
    values (new.id, new.customer_id, new.pro_id)
    on conflict (booking_id) do update set pro_id = excluded.pro_id, closed_at = null;
  end if;
  if new.status in ('closed', 'cancelled_by_customer') and new.status is distinct from old.status then
    update public.conversations set closed_at = now() where booking_id = new.id;
  end if;

  if new.status is distinct from old.status then
    select split_part(full_name, ' ', 1) into pro_name from public.profiles where id = new.pro_id;
    if new.status in ('accepted', 'on_the_way', 'arrived', 'in_progress', 'completed', 'cancelled_by_pro') then
      perform public.notify(new.customer_id, 'booking_' || new.status,
        case new.status
          when 'accepted'    then coalesce(pro_name, 'A professional') || ' accepted your booking'
          when 'on_the_way'  then coalesce(pro_name, 'Your professional') || ' is on the way'
          when 'arrived'     then coalesce(pro_name, 'Your professional') || ' has arrived'
          when 'in_progress' then 'Work has started'
          when 'completed'   then 'Job completed'
          else 'Your professional cancelled' end,
        case new.status
          when 'completed' then 'Your service record and warranty are ready for ' || new.ref || '. Rate the job to earn points.'
          when 'cancelled_by_pro' then 'We are finding someone else for ' || new.ref || '.'
          else 'Booking ' || new.ref || '.' end,
        jsonb_build_object('booking_id', new.id));
    end if;
  end if;
  return new;
end;
$$;
create trigger bookings_on_change after update on public.bookings
  for each row execute function public.on_booking_change();

-- --------------------------------------------------------------- grants ------
do $$
declare f text;
begin
  foreach f in array array[
    'create_booking', 'cancel_booking', 'reschedule_booking', 'report_problem', 'submit_review',
    'create_warranty_claim', 'place_order', 'cancel_order', 'redeem_voucher', 'set_default_address',
    'delete_my_account', 'my_bookings', 'booking_detail', 'my_records', 'household_history',
    'my_orders', 'get_available_slots', 'available_pros', 'earliest_team_slot', 'pro_profile',
    'popular_services', 'escalate_overdue_claims', 'fallback_to_fixit_team', 'offer_next_pro',
    'do_assign_team', 'pro_is_free', 'suggest_fixit_team_member', 'pro_card', 'booking_json', 'record_json'
  ] loop
    execute format('revoke execute on function public.%I from anon', f);
  end loop;
end $$;
-- Internal helpers: not callable by any client.
revoke execute on function public.fallback_to_fixit_team from authenticated;
revoke execute on function public.offer_next_pro from authenticated;
revoke execute on function public.do_assign_team from authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.orders, public.conversations;
  end if;
end $$;
