-- =============================================================================
-- Professional flows: offers (accept / reject / expiry), job steps, location,
-- completion form -> service record, warranty claims, availability,
-- verification, and read models for the professional app.
-- =============================================================================

create or replace function public.commission_percent()
returns numeric
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((public.setting('commission_percent'))::text::numeric, 15);
$$;

-- Recomputes a pro's acceptance rate from their answered offers.
create or replace function public.refresh_acceptance_rate(p_pro uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  rate numeric;
begin
  select round(100.0 * count(*) filter (where status = 'accepted')
               / nullif(count(*) filter (where status in ('accepted', 'rejected', 'expired')), 0), 2)
    into rate
    from public.booking_request_offers where professional_id = p_pro;
  perform set_config('app.bypass_protect', 'on', true);
  update public.professionals set acceptance_rate = coalesce(rate, 100) where id = p_pro;
  perform set_config('app.bypass_protect', 'off', true);
end;
$$;

-- ------------------------------------------------------------ offers ---------
-- Offers not answered in time expire; the booking moves on to the next pro
-- (or Fixit Team). Called by both apps on load, and by pg_cron where present.
create or replace function public.expire_offers()
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  o record;
  n int := 0;
begin
  for o in
    update public.booking_request_offers set status = 'expired', responded_at = now()
     where status = 'pending' and expires_at <= now()
    returning booking_id, professional_id
  loop
    n := n + 1;
    perform public.refresh_acceptance_rate(o.professional_id);
    if exists (select 1 from public.bookings where id = o.booking_id and status = 'requested')
       and not exists (select 1 from public.booking_request_offers
                       where booking_id = o.booking_id and status = 'pending') then
      update public.bookings set status = 'expired' where id = o.booking_id;
      perform public.offer_next_pro(o.booking_id);
    end if;
  end loop;
  return n;
end;
$$;

create or replace function public.respond_to_offer(p_offer uuid, p_accept boolean, p_reason text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  o public.booking_request_offers;
  b public.bookings;
  pro_name text;
begin
  select * into o from public.booking_request_offers
   where id = p_offer and professional_id = auth.uid() for update;
  if o.id is null then
    raise exception 'Request not found' using errcode = '42501';
  end if;
  if o.status <> 'pending' or o.expires_at <= now() then
    raise exception 'This request has expired or was already answered' using errcode = '22023';
  end if;
  select * into b from public.bookings where id = o.booking_id for update;
  if b.status <> 'requested' then
    raise exception 'This booking is no longer available' using errcode = '22023';
  end if;

  if p_accept then
    -- Double-check the calendar: the pro may have accepted something else.
    if not public.pro_is_free(auth.uid(), b.scheduled_start, b.scheduled_end, b.id) then
      raise exception 'You already have a job at this time' using errcode = '22023';
    end if;
    update public.booking_request_offers set status = 'accepted', responded_at = now() where id = p_offer;
    update public.booking_request_offers set status = 'withdrawn'
     where booking_id = b.id and id <> p_offer and status = 'pending';
    update public.bookings set pro_id = auth.uid(), status = 'accepted' where id = b.id;
  else
    if coalesce(p_reason, '') not in ('too_far', 'busy', 'not_my_skill', 'other') then
      raise exception 'Pick a reason' using errcode = '22023';
    end if;
    update public.booking_request_offers
       set status = 'rejected', responded_at = now(), reject_reason = p_reason
     where id = p_offer;
    update public.bookings set status = 'rejected' where id = b.id;
    perform public.offer_next_pro(b.id);
  end if;
  perform public.refresh_acceptance_rate(auth.uid());
end;
$$;

-- --------------------------------------------------------- job steps ---------
-- accepted -> on_the_way -> arrived -> in_progress. Completion goes through
-- complete_job(). The transition trigger still validates every move.
create or replace function public.pro_set_status(p_booking uuid, p_status public.booking_status)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
begin
  select * into b from public.bookings where id = p_booking and pro_id = auth.uid() for update;
  if b.id is null then
    raise exception 'Job not found' using errcode = '42501';
  end if;
  if not (b.status, p_status) in (('accepted', 'on_the_way'), ('on_the_way', 'arrived'), ('arrived', 'in_progress')) then
    raise exception 'You can''t move this job from % to %', b.status, p_status using errcode = '22023';
  end if;
  update public.bookings set status = p_status where id = p_booking;
end;
$$;

-- The pro can't do the job after all. Independent pros cancel; Fixit Team
-- members flag a problem. Either way Fixit Team takes over (section 4.9).
create or replace function public.pro_drop_job(p_booking uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
  team boolean;
begin
  select * into b from public.bookings where id = p_booking and pro_id = auth.uid() for update;
  if b.id is null then
    raise exception 'Job not found' using errcode = '42501';
  end if;
  if b.status not in ('accepted', 'on_the_way') then
    raise exception 'This job can no longer be handed back' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(p_reason, ''))) < 3 then
    raise exception 'Tell us why' using errcode = '22023';
  end if;
  select pro_type = 'fixit_team' into team from public.professionals where id = auth.uid();
  insert into public.booking_status_events (booking_id, from_status, to_status, actor_id, note)
  values (p_booking, b.status, b.status, auth.uid(), 'handed_back: ' || trim(p_reason));
  if not team then
    update public.bookings set status = 'cancelled_by_pro' where id = p_booking;
  end if;
  perform public.fallback_to_fixit_team(p_booking, 'pro_cancelled');
end;
$$;

-- ---------------------------------------------------------- complete_job ------
-- The completion form, in one transaction: service record with invoice
-- number FX-YYYY-000123, parts and photos, warranty expiry, payment row,
-- reward points (and a pending referral bonus), pro stats, status change.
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
                                      warranty_by_fixit, payment_method)
  values (b.id, b.customer_id, auth.uid(), b.service_id, invoice, coalesce(p_scope_chips, '{}'),
          nullif(trim(p_scope_text), ''), p_labour, p_visit, parts_total, disc, total,
          nullif(trim(p_notes), ''), p_warranty_days, now() + make_interval(days => p_warranty_days),
          team, p_payment)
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

-- ------------------------------------------------------ warranty claims ------
-- Accept: schedule a free revisit (a new booking linked to the claim).
-- Reject: the claim escalates to the admin with the pro's reason.
create or replace function public.respond_to_claim(
  p_claim uuid, p_accept boolean, p_revisit timestamptz default null, p_reason text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.warranty_claims;
  r public.service_records;
  b public.bookings;
  new_id uuid;
begin
  select * into c from public.warranty_claims where id = p_claim and professional_id = auth.uid() for update;
  if c.id is null then
    raise exception 'Claim not found' using errcode = '42501';
  end if;
  if c.status <> 'submitted' then
    raise exception 'This claim was already answered' using errcode = '22023';
  end if;
  select * into r from public.service_records where id = c.record_id;
  select * into b from public.bookings where id = r.booking_id;

  if not p_accept then
    if char_length(trim(coalesce(p_reason, ''))) < 5 then
      raise exception 'Give the customer a reason' using errcode = '22023';
    end if;
    update public.warranty_claims
       set status = 'escalated', reject_reason = trim(p_reason), escalated_at = now()
     where id = p_claim;
    perform public.notify(c.customer_id, 'warranty_claim_escalated', 'Warranty claim sent to Fixit',
      'The professional could not accept your claim. Fixit staff will review it.', jsonb_build_object('record_id', r.id));
    return null;
  end if;

  if p_revisit is null or p_revisit < now() + interval '30 minutes' then
    raise exception 'Pick a revisit time in the future' using errcode = '22023';
  end if;
  insert into public.bookings (customer_id, pro_id, service_id, status, fulfilment_type, fallback_reason,
                               scheduled_start, scheduled_end, problem_text, estimated_min, estimated_max,
                               payment_method, area_id, landmark, warranty_claim_id)
  values (b.customer_id, auth.uid(), b.service_id, 'accepted', b.fulfilment_type,
          case when b.fulfilment_type = 'fixit_team' then 'warranty_revisit'::public.fallback_reason end,
          p_revisit, p_revisit + interval '2 hours', 'Warranty revisit: ' || c.description,
          0, 0, b.payment_method, b.area_id, b.landmark, c.id)
  returning id into new_id;
  insert into public.booking_addresses (booking_id, district, ward_tole, landmark, lat, lng)
  select new_id, district, ward_tole, landmark, lat, lng from public.booking_addresses where booking_id = b.id;
  insert into public.conversations (booking_id, customer_id, pro_id) values (new_id, b.customer_id, auth.uid());
  update public.warranty_claims set status = 'revisit_scheduled', revisit_booking_id = new_id where id = p_claim;
  perform public.notify(c.customer_id, 'warranty_revisit', 'Warranty revisit scheduled',
    'Your professional will come back for free.', jsonb_build_object('booking_id', new_id));
  return new_id;
end;
$$;

-- -------------------------------------------------------- availability -------
-- Replaces the pro's weekly pattern in one go.
create or replace function public.save_availability(p_rules jsonb, p_buffer int)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  r jsonb;
begin
  if not exists (select 1 from public.professionals where id = auth.uid() and pro_type = 'independent') then
    raise exception 'Only independent professionals set their own availability' using errcode = '42501';
  end if;
  if p_buffer not between 0 and 180 then
    raise exception 'Travel buffer must be 0–180 minutes' using errcode = '22023';
  end if;
  delete from public.availability_rules where professional_id = auth.uid();
  for r in select * from jsonb_array_elements(coalesce(p_rules, '[]')) loop
    if (r ->> 'end')::time <= (r ->> 'start')::time then
      raise exception 'Each time range must end after it starts' using errcode = '22023';
    end if;
    insert into public.availability_rules (professional_id, weekday, start_time, end_time, max_bookings_day)
    values (auth.uid(), (r ->> 'weekday')::smallint, (r ->> 'start')::time, (r ->> 'end')::time,
            coalesce((r ->> 'max')::smallint, 4));
  end loop;
  update public.professionals set travel_buffer_min = p_buffer where id = auth.uid();
end;
$$;

-- ---------------------------------------------------------- verification -----
create or replace function public.submit_verification()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  pro public.professionals;
begin
  select * into pro from public.professionals where id = auth.uid() for update;
  if pro.id is null then
    raise exception 'Not a professional account' using errcode = '42501';
  end if;
  if pro.verification_status not in ('draft', 'needs_info', 'rejected') then
    raise exception 'Your documents are already with Fixit' using errcode = '22023';
  end if;
  if not exists (select 1 from public.professional_skills where professional_id = pro.id) then
    raise exception 'Pick at least one trade' using errcode = '22023';
  end if;
  if not exists (select 1 from public.professional_areas where professional_id = pro.id) then
    raise exception 'Pick at least one service area' using errcode = '22023';
  end if;
  if (select count(distinct doc_type) from public.verification_documents
       where professional_id = pro.id and doc_type in ('citizenship_front', 'citizenship_back', 'selfie')) < 3 then
    raise exception 'Upload both sides of your citizenship and a selfie' using errcode = '22023';
  end if;
  perform set_config('app.bypass_protect', 'on', true);
  update public.professionals set verification_status = 'pending', verification_note = null where id = pro.id;
  perform set_config('app.bypass_protect', 'off', true);
  perform public.write_audit('submit_verification', 'professional', pro.id::text);
end;
$$;

-- Default weekly hours for a newly approved pro (Sun–Fri 9–6), so they can
-- receive jobs straight away; they adjust it in Availability.
create or replace function public.seed_default_availability()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.verification_status = 'approved' and old.verification_status is distinct from 'approved'
     and new.pro_type = 'independent'
     and not exists (select 1 from public.availability_rules where professional_id = new.id) then
    insert into public.availability_rules (professional_id, weekday, start_time, end_time)
    select new.id, d, '09:00', '18:00' from generate_series(0, 5) d;
  end if;
  return new;
end;
$$;
create trigger professionals_default_availability after update of verification_status on public.professionals
  for each row execute function public.seed_default_availability();

-- ------------------------------------------------------------ read models ----
create or replace function public.customer_card(p_user uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p.id, 'first_name', split_part(p.full_name, ' ', 1), 'full_name', p.full_name,
    'jobs', (select count(*) from public.bookings b where b.customer_id = p.id and b.status in ('completed', 'closed')),
    'member_since', p.created_at)
    from public.profiles p where p.id = p_user;
$$;

-- A booking as the professional sees it. The exact address and phone only
-- appear once the job is theirs (RLS rule, repeated here).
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
    'area_name', a.name, 'area_name_ne', a.name_ne, 'landmark', b.landmark,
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
                                         'commission', case when r.warranty_by_fixit then 0
                                                            else round(r.total * public.commission_percent() / 100) end,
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

-- New requests (pending offers) and recently rejected / expired ones.
create or replace function public.pro_requests()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(public.pro_job_json(b, o) order by o.offered_at desc), '[]')
    from public.booking_request_offers o
    join public.bookings b on b.id = o.booking_id
   where o.professional_id = auth.uid()
     and (o.status = 'pending' and o.expires_at > now()
          or o.status in ('rejected', 'expired') and o.responded_at > now() - interval '30 days');
$$;

-- Every job assigned to me.
create or replace function public.pro_jobs()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(public.pro_job_json(b) order by b.scheduled_start), '[]')
    from public.bookings b where b.pro_id = auth.uid();
$$;

create or replace function public.pro_job_detail(p_booking uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select public.pro_job_json(b, o)
    from public.bookings b
    left join public.booking_request_offers o on o.booking_id = b.id and o.professional_id = auth.uid()
   where b.id = p_booking
     and (b.pro_id = auth.uid() or o.id is not null);
$$;

-- Dashboard numbers. Week = the last 7 days; earnings are net of commission
-- (Fixit Team are salaried, so they see jobs and hours instead).
create or replace function public.pro_dashboard()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with me as (select * from public.professionals where id = auth.uid()),
  recs as (select r.* from public.service_records r where r.professional_id = auth.uid())
  select jsonb_build_object(
    'online', me.online, 'pro_type', me.pro_type, 'verification_status', me.verification_status,
    'verification_note', me.verification_note, 'rating_avg', me.rating_avg, 'rating_count', me.rating_count,
    'jobs_completed', me.jobs_completed, 'acceptance_rate', me.acceptance_rate,
    'commission_percent', public.commission_percent(),
    'new_requests', (select count(*) from public.booking_request_offers o
                      where o.professional_id = me.id and o.status = 'pending' and o.expires_at > now()),
    'today_jobs', (select count(*) from public.bookings b where b.pro_id = me.id
                    and (b.scheduled_start at time zone 'Asia/Kathmandu')::date = (now() at time zone 'Asia/Kathmandu')::date
                    and b.status in ('accepted', 'on_the_way', 'arrived', 'in_progress', 'completed')),
    'week_gross', (select coalesce(sum(total), 0) from recs where completed_at > now() - interval '7 days'),
    'week_net', (select coalesce(sum(total - case when warranty_by_fixit then 0
                                                  else round(total * public.commission_percent() / 100) end), 0)
                   from recs where completed_at > now() - interval '7 days'),
    'month_jobs', (select count(*) from recs where completed_at > date_trunc('month', now())),
    'month_hours', (select round(coalesce(sum(extract(epoch from (done.created_at - started.created_at)) / 3600), 0)::numeric, 1)
                      from recs r
                      join lateral (select min(created_at) created_at from public.booking_status_events
                                     where booking_id = r.booking_id and to_status = 'in_progress') started on true
                      join lateral (select min(created_at) created_at from public.booking_status_events
                                     where booking_id = r.booking_id and to_status = 'completed') done on true
                     where r.completed_at > date_trunc('month', now())),
    'open_claims', (select count(*) from public.warranty_claims w where w.professional_id = me.id and w.status = 'submitted'),
    'docs', coalesce((select jsonb_agg(d.doc_type) from public.verification_documents d where d.professional_id = me.id), '[]')
  ) from me;
$$;

-- Per-job money: gross, commission, net, plus payouts marked by the admin.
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
          'gross', r.total,
          'commission', case when r.warranty_by_fixit then 0 else round(r.total * public.commission_percent() / 100) end,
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
    'payouts', coalesce((select jsonb_agg(to_jsonb(po) order by po.period_end desc)
                           from public.payouts po where po.professional_id = auth.uid()), '[]')
  );
$$;

create or replace function public.pro_claims()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', w.id, 'status', w.status, 'description', w.description, 'photo_paths', w.photo_paths,
      'preferred_start', w.preferred_start, 'respond_by', w.respond_by, 'reject_reason', w.reject_reason,
      'created_at', w.created_at, 'revisit_booking_id', w.revisit_booking_id,
      'record_id', r.id, 'booking_id', r.booking_id, 'invoice_no', r.invoice_no, 'scope_text', r.scope_text,
      'completed_at', r.completed_at, 'warranty_expires_at', r.warranty_expires_at,
      'service_name', s.name, 'service_name_ne', s.name_ne, 'category_icon', c.icon,
      'customer', public.customer_card(w.customer_id),
      'area_name', a.name, 'landmark', b.landmark) order by w.created_at desc), '[]')
    from public.warranty_claims w
    join public.service_records r on r.id = w.record_id
    join public.services s on s.id = r.service_id
    join public.categories c on c.id = s.category_id
    join public.bookings b on b.id = r.booking_id
    join public.service_areas a on a.id = b.area_id
   where w.professional_id = auth.uid();
$$;

-- --------------------------------------------------------------- grants ------
do $$
declare f text;
begin
  foreach f in array array[
    'commission_percent', 'refresh_acceptance_rate', 'expire_offers', 'respond_to_offer', 'pro_set_status',
    'pro_drop_job', 'complete_job', 'respond_to_claim', 'save_availability', 'submit_verification',
    'customer_card', 'pro_job_json', 'pro_requests', 'pro_jobs', 'pro_job_detail', 'pro_dashboard',
    'pro_earnings', 'pro_claims'
  ] loop
    execute format('revoke execute on function public.%I from anon', f);
  end loop;
end $$;
revoke execute on function public.refresh_acceptance_rate from authenticated;
revoke execute on function public.customer_card from authenticated;
revoke execute on function public.pro_job_json from authenticated;

-- The customer can see records of the pro's photos; the pro can read the
-- customer's name on shared bookings (already covered by profiles RLS).
-- Pros may rate customers after a job (reviews: write own, see RLS file).
