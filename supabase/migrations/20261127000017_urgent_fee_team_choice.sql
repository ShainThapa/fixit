-- Urgent / ASAP surcharge, and booking the Fixit Team on purpose.
--
-- 1. app_settings.urgent_fee (NPR, admin-editable): added to the estimate of
--    urgent or ASAP bookings and kept on the booking as urgent_fee.
-- 2. fallback_reason 'customer_choice': the customer picked Fixit Team
--    employees even though independent pros were free.

alter type public.fallback_reason add value if not exists 'customer_choice';

insert into public.app_settings (key, value, description) values
  ('urgent_fee', '300', 'Extra charge (NPR) for urgent / ASAP bookings')
on conflict (key) do nothing;

create or replace function public.urgent_fee()
returns int
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((public.setting('urgent_fee'))::text::int, 300);
$$;

alter table public.bookings
  add column urgent_fee int not null default 0 check (urgent_fee >= 0);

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
    disc := least(v.value, svc.price_min);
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
