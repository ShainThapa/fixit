-- Pros name the places they cover; bookings keep the customer's place name.
--
-- 1. professional_places: places a pro covers, typed freely (many Lalitpur
--    places are not in the localities list). Each is tied to a service area,
--    and the pro's professional_areas are the areas of their places.
-- 2. Area change requests carry places; approving one replaces both.
-- 3. bookings.locality: the place name from the customer's address, shown to
--    the pro with the area (coarse, like the area, so fine before accepting).

-- ------------------------------------------------------- 1. pro places ----
create table public.professional_places (
  professional_id uuid not null references public.professionals (id) on delete cascade,
  name            text not null check (char_length(name) between 1 and 120),
  area_id         int not null references public.service_areas (id) on delete cascade,
  created_at      timestamptz not null default now(),
  primary key (professional_id, name)
);
alter table public.professional_places enable row level security;
create policy "professional_places: read" on public.professional_places
  for select to authenticated using (true);
-- Like professional_areas: verified pros change places through a request.
create policy "professional_places: own while not approved" on public.professional_places for all
  using (professional_id = auth.uid() and not public.is_approved_pro(auth.uid()))
  with check (professional_id = auth.uid() and not public.is_approved_pro(auth.uid()));
create policy "professional_places: admin" on public.professional_places for all
  using (public.is_admin()) with check (public.is_admin());

-- ------------------------------------------- 2. requests carry places ----
alter table public.area_change_requests add column places jsonb not null default '[]';

drop function public.pro_request_area_change(int[], int, text);

-- p_places: [{"name": "Dhapakhel", "area_id": 12}, ...]
create or replace function public.pro_request_area_change(p_places jsonb, p_base_area int, p_note text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  pro public.professionals;
  places jsonb;
  areas int[];
  request_id uuid;
  admin_id uuid;
begin
  select * into pro from public.professionals where id = uid;
  if pro.id is null then
    raise exception 'Only professionals can request an area change' using errcode = '42501';
  end if;
  if pro.verification_status <> 'approved' then
    raise exception 'Not verified yet: change your places in your profile setup' using errcode = '22023';
  end if;

  -- Keep places with a name and an active area, one per name.
  select coalesce(jsonb_agg(jsonb_build_object('name', p.name, 'area_id', p.area_id) order by p.name), '[]'),
         array_agg(distinct p.area_id)
    into places, areas
    from (select distinct on (lower(trim(e ->> 'name'))) trim(e ->> 'name') as name, (e ->> 'area_id')::int as area_id
            from jsonb_array_elements(coalesce(p_places, '[]')) e
           where char_length(trim(coalesce(e ->> 'name', ''))) between 1 and 120) p
    join public.service_areas a on a.id = p.area_id and a.active;
  if areas is null then
    raise exception 'Add at least one place you work in' using errcode = '22023';
  end if;
  if p_base_area is null or not (p_base_area = any (areas)) then
    p_base_area := areas[1];
  end if;

  delete from public.area_change_requests where professional_id = uid and status = 'pending';
  insert into public.area_change_requests (professional_id, area_ids, base_area_id, places, note)
  values (uid, areas, p_base_area, places, nullif(trim(p_note), ''))
  returning id into request_id;

  for admin_id in select id from public.profiles where role in ('admin', 'super_admin') and status = 'active' loop
    perform public.notify(admin_id, 'area_change_requested', 'Area change request',
                          (select full_name from public.profiles where id = uid) || ' wants to change service areas.',
                          jsonb_build_object('request_id', request_id));
  end loop;
  return request_id;
end;
$$;
revoke execute on function public.pro_request_area_change(jsonb, int, text) from public, anon;
grant execute on function public.pro_request_area_change(jsonb, int, text) to authenticated;

create or replace function public.admin_decide_area_change(p_request uuid, p_approve boolean, p_note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  r public.area_change_requests;
begin
  if not public.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  select * into r from public.area_change_requests where id = p_request for update;
  if r.id is null or r.status <> 'pending' then
    raise exception 'This request has already been handled' using errcode = '22023';
  end if;

  if p_approve then
    delete from public.professional_areas where professional_id = r.professional_id;
    insert into public.professional_areas (professional_id, area_id)
    select r.professional_id, unnest(r.area_ids);
    delete from public.professional_places where professional_id = r.professional_id;
    insert into public.professional_places (professional_id, name, area_id)
    select r.professional_id, e ->> 'name', (e ->> 'area_id')::int
      from jsonb_array_elements(r.places) e
    on conflict do nothing;
    update public.professionals set base_area_id = r.base_area_id where id = r.professional_id;
  end if;

  update public.area_change_requests
     set status = case when p_approve then 'approved'::public.request_status else 'rejected'::public.request_status end,
         admin_note = nullif(trim(p_note), ''),
         decided_by = auth.uid(),
         decided_at = now()
   where id = r.id;

  perform public.notify(
    r.professional_id,
    case when p_approve then 'area_change_approved' else 'area_change_rejected' end,
    case when p_approve then 'Service areas updated' else 'Area change not approved' end,
    case when p_approve then 'Your new service areas are now active.'
         else coalesce('Reason: ' || nullif(trim(p_note), ''), 'Contact Fixit support for details.') end,
    jsonb_build_object('request_id', r.id)
  );
end;
$$;

-- Admin list: places as "Dhapakhel (Satdobato)", current and requested.
create or replace function public.admin_area_change_requests()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
      'id', r.id,
      'professional_id', r.professional_id,
      'pro_name', pr.full_name,
      'phone', pr.phone,
      'status', r.status,
      'note', r.note,
      'admin_note', r.admin_note,
      'created_at', r.created_at,
      'decided_at', r.decided_at,
      'new_areas', (select jsonb_agg(a.name order by a.name) from public.service_areas a where a.id = any (r.area_ids)),
      'new_places', (select jsonb_agg((e ->> 'name') || ' (' || a.name || ')' order by e ->> 'name')
                       from jsonb_array_elements(r.places) e
                       join public.service_areas a on a.id = (e ->> 'area_id')::int),
      'new_base', (select name from public.service_areas where id = r.base_area_id),
      'current_areas', (select jsonb_agg(a.name order by a.name)
                          from public.professional_areas pa join public.service_areas a on a.id = pa.area_id
                         where pa.professional_id = r.professional_id),
      'current_places', (select jsonb_agg(pp.name || ' (' || a.name || ')' order by pp.name)
                           from public.professional_places pp join public.service_areas a on a.id = pp.area_id
                          where pp.professional_id = r.professional_id)
    ) order by (r.status = 'pending') desc, r.created_at desc)
    from public.area_change_requests r
    join public.profiles pr on pr.id = r.professional_id
  ), '[]'::jsonb);
end;
$$;

-- ------------------------------------------- 3. place name on bookings ----
alter table public.bookings
  add column locality text check (locality is null or char_length(locality) <= 120);

-- Bookings are created from a saved address (area + landmark); copy that
-- address's place name so the pro sees "Dhapakhel, Satdobato".
create or replace function public.booking_set_locality()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.locality is null then
    select ad.locality into new.locality
      from public.addresses ad
     where ad.user_id = new.customer_id and ad.area_id = new.area_id and ad.landmark = new.landmark
     order by ad.is_default desc, ad.updated_at desc
     limit 1;
  end if;
  return new;
end;
$$;
create trigger bookings_set_locality before insert on public.bookings
  for each row execute function public.booking_set_locality();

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
revoke execute on function public.pro_job_json from authenticated;
