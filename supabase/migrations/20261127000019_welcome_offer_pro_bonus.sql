-- Welcome offer for new customers, and a 30-job bonus for pros.
--
-- 1. Welcome offer: every customer can redeem ONE free-service voucher
--    (welcome_offer_value, NPR 1,000) within welcome_offer_days (7) of
--    joining. It is a full-value voucher: the bill is covered up to its value
--    and the whole voucher is used even if the job costs less.
-- 2. Vouchers are Fixit's offers, so Fixit pays the pro the part the customer
--    didn't (service_records.fixit_covered): earnings and payouts count it.
-- 3. Independent pros get a one-time bonus (pro_bonus_amount, NPR 3,000) when
--    they complete pro_bonus_jobs (30) jobs, paid with their next payout.

insert into public.app_settings (key, value, description) values
  ('welcome_offer_value', '1000', 'Welcome offer: free service value (NPR), once per customer'),
  ('welcome_offer_days',  '7',    'Days after joining that a customer can redeem the welcome offer'),
  ('pro_bonus_jobs',      '30',   'Completed jobs that earn a pro the one-time bonus'),
  ('pro_bonus_amount',    '3000', 'One-time bonus (NPR) for pros reaching pro_bonus_jobs')
on conflict (key) do nothing;

-- --------------------------------------------------------- welcome offer ---
alter table public.reward_catalog add column key text unique;
insert into public.reward_catalog (key, kind, title, title_ne, description, description_ne, value, points_cost,
                                   active, sort_order)
values ('welcome_offer', 'booking', 'Welcome offer: free service', 'स्वागत अफर: निःशुल्क सेवा',
        'One free service up to NPR 1,000 for new customers.', 'नयाँ ग्राहकका लागि रु १,००० सम्मको एउटा निःशुल्क सेवा।',
        1000, 1, false, -1)  -- inactive: not in the points catalogue, only redeemed as the welcome offer
on conflict (key) do nothing;

alter table public.user_vouchers add column full_value boolean not null default false;
-- One welcome voucher per customer.
create unique index user_vouchers_one_welcome on public.user_vouchers (user_id) where full_value;

create or replace function public.welcome_offer_status()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  joined timestamptz;
  ends timestamptz;
  v public.user_vouchers;
begin
  select created_at into joined from public.profiles where id = uid and role = 'customer';
  if joined is null then
    return jsonb_build_object('eligible', false);
  end if;
  ends := joined + make_interval(days => coalesce((public.setting('welcome_offer_days'))::text::int, 7));
  select * into v from public.user_vouchers where user_id = uid and full_value;
  return jsonb_build_object(
    'value', coalesce((public.setting('welcome_offer_value'))::text::int, 1000),
    'ends_at', ends,
    'eligible', v.id is null and now() < ends,
    'voucher_id', v.id,
    'voucher_expires_at', v.expires_at,
    'used', v.used_at is not null
  );
end;
$$;
revoke execute on function public.welcome_offer_status() from public, anon;
grant execute on function public.welcome_offer_status() to authenticated;

create or replace function public.claim_welcome_offer()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  joined timestamptz;
  ends timestamptz;
  amount int := coalesce((public.setting('welcome_offer_value'))::text::int, 1000);
  v public.user_vouchers;
begin
  select created_at into joined from public.profiles where id = uid and role = 'customer';
  if joined is null then
    raise exception 'The welcome offer is for customers' using errcode = '42501';
  end if;
  ends := joined + make_interval(days => coalesce((public.setting('welcome_offer_days'))::text::int, 7));
  if now() >= ends then
    raise exception 'The welcome offer has ended' using errcode = '22023';
  end if;
  if exists (select 1 from public.user_vouchers where user_id = uid and full_value) then
    raise exception 'You have already redeemed the welcome offer' using errcode = '22023';
  end if;

  insert into public.user_vouchers (user_id, catalog_id, code, kind, value, full_value, expires_at)
  values (uid, (select id from public.reward_catalog where key = 'welcome_offer'),
          'WELCOME-' || upper(substr(md5(gen_random_uuid()::text), 1, 6)), 'booking', amount, true, ends)
  returning * into v;

  perform public.notify(uid, 'welcome_offer', 'Free service voucher added',
    'Use your NPR ' || amount || ' voucher on your next booking before it expires.',
    jsonb_build_object('voucher_id', v.id));
  return jsonb_build_object('id', v.id, 'code', v.code, 'value', v.value, 'expires_at', v.expires_at);
end;
$$;
revoke execute on function public.claim_welcome_offer() from public, anon;
grant execute on function public.claim_welcome_offer() to authenticated;

-- ------------------------------------------------ Fixit covers vouchers ----
alter table public.service_records
  add column fixit_covered int not null default 0 check (fixit_covered >= 0);

-- ------------------------------------------------------------- pro bonus ---
create table public.pro_bonuses (
  id              uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (id) on delete cascade,
  kind            text not null,
  amount          int not null check (amount > 0),
  awarded_at      timestamptz not null default now(),
  unique (professional_id, kind)
);
alter table public.pro_bonuses enable row level security;
create policy "pro_bonuses: own read" on public.pro_bonuses
  for select to authenticated using (professional_id = auth.uid());
create policy "pro_bonuses: admin" on public.pro_bonuses for all
  using (public.is_admin()) with check (public.is_admin());

create or replace function public.award_pro_bonus()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  goal int := coalesce((public.setting('pro_bonus_jobs'))::text::int, 30);
  amount int := coalesce((public.setting('pro_bonus_amount'))::text::int, 3000);
begin
  if new.pro_type = 'independent' and new.jobs_completed >= goal and old.jobs_completed < goal then
    insert into public.pro_bonuses (professional_id, kind, amount)
    values (new.id, 'jobs_' || goal, amount)
    on conflict do nothing;
    if found then
      perform public.notify(new.id, 'pro_bonus', 'Bonus unlocked!',
        'You completed ' || goal || ' jobs: NPR ' || amount || ' is added to your next payout.',
        jsonb_build_object('amount', amount));
    end if;
  end if;
  return new;
end;
$$;
create trigger professionals_award_bonus after update of jobs_completed on public.professionals
  for each row execute function public.award_pro_bonus();

-- ------------------------------------------- updated functions ------------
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
  fee int := 0;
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

  -- Urgent / ASAP jobs cost extra (the pro drops other work to come fast).
  if p_urgent or p_asap then
    fee := public.urgent_fee();
  end if;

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
    -- Full-value vouchers (the welcome offer) cover the final bill up to
    -- their value; others come off the lowest estimate.
    disc := case when v.full_value then v.value else least(v.value, svc.price_min) end;
    update public.user_vouchers set used_at = now() where id = v.id;
  end if;

  insert into public.bookings (customer_id, service_id, urgent, asap, scheduled_start, scheduled_end,
                               problem_chips, problem_text, estimated_min, estimated_max,
                               payment_method, area_id, landmark, discount, voucher_id, urgent_fee)
  values (uid, p_service, p_urgent or p_asap, p_asap, start_at, end_at,
          coalesce(p_chips, '{}'), nullif(trim(p_text), ''), svc.price_min + fee, svc.price_max + fee,
          p_payment, addr.area_id, addr.landmark, disc, v.id, fee)
  returning id, ref into new_id, new_ref;

  insert into public.booking_addresses (booking_id, district, ward_tole, landmark, lat, lng)
  values (new_id, addr.district, addr.ward_tole, addr.landmark, addr.lat, addr.lng);

  perform public.notify(uid, 'booking_requested', 'Booking requested',
    'We are finding a professional for ' || new_ref || '.', jsonb_build_object('booking_id', new_id));

  if p_use_team then
    -- Chosen on purpose when independent pros were free; otherwise the
    -- customer accepted the Fixit Team because nobody else was.
    perform public.fallback_to_fixit_team(
      new_id,
      case when exists (select 1 from public.available_pros(p_service, addr.area_id, start_at, end_at))
           then 'customer_choice'::public.fallback_reason
           else 'no_availability'::public.fallback_reason end
    );
  else
    perform public.offer_next_pro(new_id, p_pro_id);
  end if;

  select * into result from public.bookings where id = new_id;
  return jsonb_build_object('id', result.id, 'ref', result.ref, 'status', result.status,
                            'fulfilment_type', result.fulfilment_type,
                            'scheduled_start', result.scheduled_start);
end;
$$;

create or replace function public.complete_job(
  p_booking       uuid,
  p_scope_chips   text[],
  p_scope_text    text,
  p_parts         jsonb,      -- [{"name": "...", "qty": 1, "unit_price": 450, "product_id": null}]
  p_labour        int,
  p_visit         int,
  p_warranty_days int,
  p_photos        jsonb,      -- [{"kind": "after", "path": "<uid>/<booking>/..."}]
  p_notes         text,
  p_payment       public.payment_method
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  svc public.services;
  team boolean;
  part jsonb;
  parts_total int := 0;
  subtotal int;
  disc int;
  total int;
  rid uuid;
  invoice text;
  per int;
  pts int;
  ref_row public.referrals;
begin
  select * into b from public.bookings where id = p_booking and pro_id = auth.uid() for update;
  if b.id is null then
    raise exception 'Job not found' using errcode = '42501';
  end if;
  if b.status <> 'in_progress' then
    raise exception 'Start the work before completing the job' using errcode = '22023';
  end if;
  select * into svc from public.services where id = b.service_id;
  if p_warranty_days < svc.default_warranty_days then
    raise exception 'Warranty can''t be shorter than % days', svc.default_warranty_days using errcode = '22023';
  end if;
  if p_labour < 0 or p_visit < 0 then
    raise exception 'Charges can''t be negative' using errcode = '22023';
  end if;
  if not exists (select 1 from jsonb_array_elements(coalesce(p_photos, '[]')) x where x ->> 'kind' = 'after') then
    raise exception 'Add at least one "after" photo' using errcode = '22023';
  end if;
  if coalesce(array_length(p_scope_chips, 1), 0) = 0 and char_length(trim(coalesce(p_scope_text, ''))) < 3 then
    raise exception 'Describe the work done' using errcode = '22023';
  end if;
  for part in select * from jsonb_array_elements(coalesce(p_parts, '[]')) loop
    if (part ->> 'qty')::int < 1 or (part ->> 'unit_price')::int < 0 or trim(coalesce(part ->> 'name', '')) = '' then
      raise exception 'Check the parts list' using errcode = '22023';
    end if;
    parts_total := parts_total + (part ->> 'qty')::int * (part ->> 'unit_price')::int;
  end loop;

  subtotal := p_labour + p_visit + parts_total;
  -- Warranty revisits are free; vouchers come off the bill.
  disc := case when b.warranty_claim_id is not null then subtotal else least(b.discount, subtotal) end;
  total := subtotal - disc;
  select pro_type = 'fixit_team' into team from public.professionals where id = auth.uid();
  invoice := 'FX-' || extract(year from now())::int || '-' || lpad(nextval('public.invoice_seq')::text, 6, '0');

  insert into public.service_records (booking_id, customer_id, professional_id, service_id, invoice_no,
                                      scope_chips, scope_text, labour_charge, visit_charge, parts_total,
                                      discount, total, pro_notes, warranty_days, warranty_expires_at,
                                      warranty_by_fixit, payment_method, fixit_covered)
  values (b.id, b.customer_id, auth.uid(), b.service_id, invoice, coalesce(p_scope_chips, '{}'),
          nullif(trim(p_scope_text), ''), p_labour, p_visit, parts_total, disc, total,
          nullif(trim(p_notes), ''), p_warranty_days, now() + make_interval(days => p_warranty_days),
          team, p_payment,
          -- Vouchers are Fixit's offers: Fixit pays the pro what the customer
          -- didn't (warranty revisits are the pro's own, so not covered).
          case when b.warranty_claim_id is null then disc else 0 end)
  returning id into rid;

  for part in select * from jsonb_array_elements(coalesce(p_parts, '[]')) loop
    insert into public.record_parts (record_id, product_id, name, qty, unit_price)
    values (rid, nullif(part ->> 'product_id', '')::uuid, trim(part ->> 'name'),
            (part ->> 'qty')::int, (part ->> 'unit_price')::int);
  end loop;
  insert into public.record_photos (record_id, kind, storage_path)
  select rid, x ->> 'kind', x ->> 'path' from jsonb_array_elements(p_photos) x;

  insert into public.payments (booking_id, payer_id, method, amount, status, provider_ref)
  values (b.id, b.customer_id, p_payment, total, 'succeeded',
          case when p_payment <> 'cash' then 'MOCK-' || upper(substr(md5(b.id::text), 1, 8)) end);

  select per_amount, points into per, pts from public.reward_rules where key = 'booking_completed';
  if per is not null and total >= per then
    insert into public.reward_ledger (user_id, points, reason, booking_id)
    values (b.customer_id, (total / per) * pts, 'booking_completed', b.id);
  end if;
  -- Referral bonus on the referee's first completed booking.
  select * into ref_row from public.referrals where referee_id = b.customer_id and rewarded_at is null;
  if ref_row.id is not null then
    insert into public.reward_ledger (user_id, points, reason)
    select ref_row.referrer_id, points, 'referral' from public.reward_rules where key = 'referral';
    update public.referrals set rewarded_at = now() where id = ref_row.id;
  end if;

  perform set_config('app.bypass_protect', 'on', true);
  update public.professionals set jobs_completed = jobs_completed + 1 where id = auth.uid();
  perform set_config('app.bypass_protect', 'off', true);

  if b.warranty_claim_id is not null then
    update public.warranty_claims set status = 'resolved', resolved_at = now() where id = b.warranty_claim_id;
  end if;
  update public.bookings set status = 'completed' where id = b.id;

  return jsonb_build_object('record_id', rid, 'invoice_no', invoice, 'total', total);
end;
$$;

create or replace function public.pro_earnings()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'jobs', coalesce((select jsonb_agg(x order by x ->> 'completed_at' desc) from (
        select jsonb_build_object(
          'record_id', r.id, 'booking_id', r.booking_id, 'invoice_no', r.invoice_no, 'completed_at', r.completed_at,
          'service_name', s.name, 'service_name_ne', s.name_ne, 'category_icon', c.icon,
          'customer', split_part(p.full_name, ' ', 1), 'area_name', a.name,
          'gross', r.total + r.fixit_covered,
          'commission', case when r.warranty_by_fixit then 0
                             else round((r.total + r.fixit_covered) * public.commission_percent() / 100) end,
          'payment_method', r.payment_method, 'labour', r.labour_charge, 'parts_total', r.parts_total,
          'warranty_days', r.warranty_days, 'warranty_expires_at', r.warranty_expires_at, 'scope_text', r.scope_text) x
          from public.service_records r
          join public.services s on s.id = r.service_id
          join public.categories c on c.id = s.category_id
          join public.profiles p on p.id = r.customer_id
          join public.bookings b on b.id = r.booking_id
          join public.service_areas a on a.id = b.area_id
         where r.professional_id = auth.uid()
           and r.completed_at > now() - interval '120 days') t), '[]'),
    'bonuses', coalesce((select jsonb_agg(to_jsonb(pb) order by pb.awarded_at desc)
                           from public.pro_bonuses pb where pb.professional_id = auth.uid()), '[]'),
    'payouts', coalesce((select jsonb_agg(to_jsonb(po) order by po.period_end desc)
                           from public.payouts po where po.professional_id = auth.uid()), '[]')
  );
$$;

create or replace function public.admin_payouts()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return jsonb_build_object(
    'due', coalesce((select jsonb_agg(x order by (x ->> 'net')::int desc) from (
        select jsonb_build_object('pro_id', p.id, 'name', pr.full_name,
                                  'since', last.period_end, 'jobs', count(r.id),
                                  'gross', coalesce(sum(r.total + r.fixit_covered), 0),
                                  'fixit_covered', coalesce(sum(r.fixit_covered), 0),
                                  'commission', coalesce(sum(round((r.total + r.fixit_covered) * public.commission_percent() / 100)), 0),
                                  'bonus', bonus.amount,
                                  'net', coalesce(sum(r.total + r.fixit_covered
                                                      - round((r.total + r.fixit_covered) * public.commission_percent() / 100)), 0)
                                         + bonus.amount) x
          from public.professionals p
          join public.profiles pr on pr.id = p.id
          left join lateral (select max(period_end) period_end from public.payouts po where po.professional_id = p.id) last on true
          -- Bonuses awarded since the last payout are paid with it.
          left join lateral (select coalesce(sum(pb.amount), 0)::int amount from public.pro_bonuses pb
                              where pb.professional_id = p.id
                                and (last.period_end is null or (pb.awarded_at at time zone 'Asia/Kathmandu')::date > last.period_end)) bonus on true
          join public.service_records r on r.professional_id = p.id and not r.warranty_by_fixit
               and (last.period_end is null or (r.completed_at at time zone 'Asia/Kathmandu')::date > last.period_end)
         where p.pro_type = 'independent'
         group by p.id, pr.full_name, last.period_end, bonus.amount) t), '[]'),
    'history', coalesce((select jsonb_agg(to_jsonb(po) || jsonb_build_object('name', pr.full_name,
                                            'paid_by_name', (select full_name from public.profiles where id = po.paid_by))
                                          order by po.created_at desc)
                           from public.payouts po join public.profiles pr on pr.id = po.professional_id), '[]'));
end;
$$;

create or replace function public.pro_job_json(b public.bookings, p_offer public.booking_request_offers default null)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', b.id, 'ref', b.ref, 'status', b.status, 'fulfilment_type', b.fulfilment_type,
    'urgent', b.urgent, 'asap', b.asap, 'scheduled_start', b.scheduled_start, 'scheduled_end', b.scheduled_end,
    'problem_chips', b.problem_chips, 'problem_text', b.problem_text,
    'estimated_min', b.estimated_min, 'estimated_max', b.estimated_max,
    'payout_min', case when b.fulfilment_type = 'fixit_team' then 0
                       else floor(b.estimated_min * (100 - public.commission_percent()) / 100) end,
    'payout_max', case when b.fulfilment_type = 'fixit_team' then 0
                       else floor(b.estimated_max * (100 - public.commission_percent()) / 100) end,
    'payment_method', b.payment_method, 'warranty_claim_id', b.warranty_claim_id,
    'service_id', s.id, 'service_name', s.name, 'service_name_ne', s.name_ne,
    'default_warranty_days', s.default_warranty_days, 'quick_chips', s.quick_chips,
    'category_id', c.id, 'category_icon', c.icon, 'category_name', c.name, 'category_name_ne', c.name_ne,
    'area_name', a.name, 'area_name_ne', a.name_ne, 'landmark', b.landmark, 'locality', b.locality,
    'area_lat', a.lat, 'area_lng', a.lng,
    'distance_km', public.distance_km(ba.lat, ba.lng, a.lat, a.lng),
    'base_lat', ba.lat, 'base_lng', ba.lng,
    'customer', public.customer_card(b.customer_id),
    'photos', coalesce((select jsonb_agg(ph.storage_path) from public.booking_photos ph where ph.booking_id = b.id), '[]'),
    'offer_id', p_offer.id, 'offer_status', p_offer.status, 'offer_expires_at', p_offer.expires_at,
    'offer_reason', p_offer.reject_reason, 'offered_at', p_offer.offered_at,
    -- Only for the assigned pro:
    'address', case when b.pro_id = auth.uid()
                    then (select to_jsonb(x) - 'booking_id' from public.booking_addresses x where x.booking_id = b.id) end,
    'customer_phone', case when b.pro_id = auth.uid() and b.status in ('accepted', 'on_the_way', 'arrived', 'in_progress')
                           then (select phone from public.profiles where id = b.customer_id) end,
    'conversation_id', case when b.pro_id = auth.uid()
                            then (select cv.id from public.conversations cv where cv.booking_id = b.id) end,
    'unread', (select count(*) from public.messages m join public.conversations cv on cv.id = m.conversation_id
                where cv.booking_id = b.id and b.pro_id = auth.uid() and m.sender_id <> auth.uid() and m.read_at is null),
    'record', (select jsonb_build_object('id', r.id, 'invoice_no', r.invoice_no, 'total', r.total,
                                         'fixit_covered', r.fixit_covered,
                                         'commission', case when r.warranty_by_fixit then 0
                                                            else round((r.total + r.fixit_covered) * public.commission_percent() / 100) end,
                                         'completed_at', r.completed_at, 'warranty_expires_at', r.warranty_expires_at)
                 from public.service_records r where r.booking_id = b.id),
    'customer_rated', exists (select 1 from public.reviews rv where rv.booking_id = b.id and rv.direction = 'pro_to_customer'),
    'review', (select jsonb_build_object('rating', rv.rating, 'body', rv.body, 'tags', rv.tags)
                 from public.reviews rv where rv.booking_id = b.id and rv.direction = 'customer_to_pro'),
    'events', coalesce((select jsonb_agg(jsonb_build_object('to_status', e.to_status, 'from_status', e.from_status,
                                                          'note', e.note, 'created_at', e.created_at) order by e.created_at)
                          from public.booking_status_events e where e.booking_id = b.id and b.pro_id = auth.uid()), '[]')
  )
    from public.services s
    join public.categories c on c.id = s.category_id
    join public.service_areas a on a.id = b.area_id
    left join public.professionals pr on pr.id = auth.uid()
    left join public.service_areas ba on ba.id = pr.base_area_id
   where s.id = b.service_id;
$$;
