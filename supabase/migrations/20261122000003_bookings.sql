-- =============================================================================
-- Bookings, offers, dispatch, status history, live location.
-- =============================================================================

create type public.booking_status as enum (
  'requested', 'awaiting_dispatch', 'accepted', 'rejected', 'expired',
  'on_the_way', 'arrived', 'in_progress', 'completed',
  'cancelled_by_customer', 'cancelled_by_pro', 'disputed', 'closed'
);
create type public.fulfilment_type as enum ('marketplace', 'fixit_team');
create type public.fallback_reason as enum (
  'no_availability', 'all_rejected', 'pro_cancelled', 'no_show', 'warranty_revisit'
);
create type public.payment_method as enum ('cash', 'esewa', 'khalti');
create type public.offer_status as enum ('pending', 'accepted', 'rejected', 'expired', 'withdrawn');

create sequence public.booking_ref_seq;

create table public.bookings (
  id               uuid primary key default gen_random_uuid(),
  -- Human-friendly ID shown on the confirmation screen, e.g. BK-000123.
  ref              text not null unique
                     default 'BK-' || lpad(nextval('public.booking_ref_seq')::text, 6, '0'),
  customer_id      uuid not null references public.profiles (id),
  pro_id           uuid references public.professionals (id),
  service_id       int not null references public.services (id),
  status           public.booking_status not null default 'requested',
  fulfilment_type  public.fulfilment_type not null default 'marketplace',
  fallback_reason  public.fallback_reason,
  urgent           boolean not null default false,
  asap             boolean not null default false,
  scheduled_start  timestamptz not null,
  scheduled_end    timestamptz not null,
  problem_chips    text[] not null default '{}',
  problem_text     text check (char_length(problem_text) <= 1000),
  estimated_min    int not null,
  estimated_max    int not null,
  payment_method   public.payment_method not null default 'cash',
  -- Coarse location only (visible to pros deciding on an offer).
  -- The exact address is in booking_addresses (visible after acceptance).
  area_id          int not null references public.service_areas (id),
  landmark         text not null,
  -- Set when this booking is a warranty revisit.
  warranty_claim_id uuid,
  cancel_reason    text,
  cancellation_fee int not null default 0,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  check (scheduled_end > scheduled_start),
  check (estimated_max >= estimated_min),
  -- A Fixit Team booking must say why it fell back.
  check (fulfilment_type = 'marketplace' or fallback_reason is not null)
);
create index bookings_customer_idx on public.bookings (customer_id, created_at desc);
create index bookings_pro_idx on public.bookings (pro_id, scheduled_start);
create index bookings_status_idx on public.bookings (status);
create trigger bookings_updated_at before update on public.bookings
  for each row execute function public.set_updated_at();

-- Exact address snapshot (copied at booking time so later address edits
-- don't change history). RLS: the pro sees it only once assigned.
create table public.booking_addresses (
  booking_id uuid primary key references public.bookings (id) on delete cascade,
  district   public.district not null,
  ward_tole  text not null,
  landmark   text not null,
  lat        double precision,
  lng        double precision
);

create table public.booking_photos (
  id           uuid primary key default gen_random_uuid(),
  booking_id   uuid not null references public.bookings (id) on delete cascade,
  storage_path text not null,
  created_at   timestamptz not null default now()
);
create index booking_photos_booking_idx on public.booking_photos (booking_id);

create table public.booking_status_events (
  id          bigint generated always as identity primary key,
  booking_id  uuid not null references public.bookings (id) on delete cascade,
  from_status public.booking_status,
  to_status   public.booking_status not null,
  actor_id    uuid references public.profiles (id),
  note        text,
  created_at  timestamptz not null default now()
);
create index booking_status_events_booking_idx on public.booking_status_events (booking_id, created_at);

create table public.booking_request_offers (
  id              uuid primary key default gen_random_uuid(),
  booking_id      uuid not null references public.bookings (id) on delete cascade,
  professional_id uuid not null references public.professionals (id) on delete cascade,
  rank            smallint not null,
  status          public.offer_status not null default 'pending',
  offered_at      timestamptz not null default now(),
  expires_at      timestamptz not null,
  responded_at    timestamptz,
  reject_reason   text check (reject_reason in ('too_far', 'busy', 'not_my_skill', 'other')),
  unique (booking_id, professional_id)
);
create index offers_pro_pending_idx on public.booking_request_offers (professional_id) where status = 'pending';
create index offers_expiry_idx on public.booking_request_offers (expires_at) where status = 'pending';

create table public.dispatch_assignments (
  id              uuid primary key default gen_random_uuid(),
  booking_id      uuid not null references public.bookings (id) on delete cascade,
  professional_id uuid not null references public.professionals (id),
  assigned_by     uuid references public.profiles (id),  -- null = auto-dispatch
  auto            boolean not null default false,
  reason          public.fallback_reason not null,
  assigned_at     timestamptz not null default now()
);
create index dispatch_assignments_booking_idx on public.dispatch_assignments (booking_id);

-- Latest location of a pro on an active job. Deleted after the job.
create table public.pro_locations (
  booking_id      uuid primary key references public.bookings (id) on delete cascade,
  professional_id uuid not null references public.professionals (id) on delete cascade,
  lat             double precision not null,
  lng             double precision not null,
  heading         real,
  updated_at      timestamptz not null default now()
);

-- -------------------------------------------------- status state machine -----
-- The single source of truth for valid booking transitions. Mirrored in Dart
-- by BookingStatus.canTransitionTo (packages/fixit_core).
create or replace function public.booking_transition_allowed(
  p_from public.booking_status, p_to public.booking_status
)
returns boolean
language sql
immutable
as $$
  select case p_from
    when 'requested'         then p_to in ('accepted', 'rejected', 'expired', 'awaiting_dispatch', 'cancelled_by_customer')
    when 'rejected'          then p_to in ('requested', 'awaiting_dispatch', 'cancelled_by_customer')
    when 'expired'           then p_to in ('requested', 'awaiting_dispatch', 'cancelled_by_customer')
    when 'awaiting_dispatch' then p_to in ('accepted', 'cancelled_by_customer')
    when 'accepted'          then p_to in ('on_the_way', 'cancelled_by_customer', 'cancelled_by_pro', 'awaiting_dispatch')
    when 'on_the_way'        then p_to in ('arrived', 'cancelled_by_pro', 'awaiting_dispatch', 'disputed')
    when 'arrived'           then p_to in ('in_progress', 'disputed')
    when 'in_progress'       then p_to in ('completed', 'disputed')
    when 'completed'         then p_to in ('closed', 'disputed')
    when 'cancelled_by_pro'  then p_to in ('requested', 'awaiting_dispatch')
    when 'disputed'          then p_to in ('completed', 'closed')
    else false  -- cancelled_by_customer, closed: terminal
  end;
$$;

-- Runs on every status change, whoever makes it (client, function or admin),
-- so an invalid transition can never be stored. Also writes the history row
-- and removes the live location once the pro is no longer travelling.
create or replace function public.enforce_booking_transition()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status is distinct from old.status then
    if not public.booking_transition_allowed(old.status, new.status) then
      raise exception 'Invalid booking status change: % -> %', old.status, new.status
        using errcode = '22023';
    end if;
    insert into public.booking_status_events (booking_id, from_status, to_status, actor_id)
    values (new.id, old.status, new.status, auth.uid());
    if old.status = 'on_the_way' then
      delete from public.pro_locations where booking_id = new.id;
    end if;
  end if;
  return new;
end;
$$;
create trigger bookings_enforce_transition before update of status on public.bookings
  for each row execute function public.enforce_booking_transition();

create or replace function public.log_booking_created()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.booking_status_events (booking_id, from_status, to_status, actor_id)
  values (new.id, null, new.status, auth.uid());
  return new;
end;
$$;
create trigger bookings_log_created after insert on public.bookings
  for each row execute function public.log_booking_created();

-- Location rows are only allowed while the booking is on_the_way.
create or replace function public.check_pro_location()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.bookings b
    where b.id = new.booking_id and b.pro_id = new.professional_id and b.status = 'on_the_way'
  ) then
    raise exception 'Location can only be shared while on the way' using errcode = '42501';
  end if;
  new.updated_at = now();
  return new;
end;
$$;
create trigger pro_locations_check before insert or update on public.pro_locations
  for each row execute function public.check_pro_location();
