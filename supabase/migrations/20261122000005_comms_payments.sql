-- =============================================================================
-- Chat, notifications, payments (mock provider), payouts.
-- =============================================================================

create type public.payment_status as enum ('pending', 'succeeded', 'failed', 'refunded');

-- One conversation per booking.
create table public.conversations (
  id          uuid primary key default gen_random_uuid(),
  booking_id  uuid not null unique references public.bookings (id) on delete cascade,
  customer_id uuid not null references public.profiles (id),
  pro_id      uuid not null references public.profiles (id),
  -- Read-only once the booking is closed.
  closed_at   timestamptz,
  created_at  timestamptz not null default now()
);

create table public.messages (
  id              bigint generated always as identity primary key,
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  sender_id       uuid not null references public.profiles (id),
  body            text check (char_length(body) <= 2000),
  photo_path      text,
  read_at         timestamptz,
  created_at      timestamptz not null default now(),
  check (body is not null or photo_path is not null)
);
create index messages_conversation_idx on public.messages (conversation_id, created_at);

create table public.notifications (
  id         bigint generated always as identity primary key,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  kind       text not null,          -- e.g. booking_accepted, warranty_expiring
  title      text not null,
  body       text not null,
  data       jsonb not null default '{}',
  read_at    timestamptz,
  created_at timestamptz not null default now()
);
create index notifications_user_idx on public.notifications (user_id, created_at desc);

create or replace function public.notify(
  p_user uuid, p_kind text, p_title text, p_body text, p_data jsonb default '{}'
)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.notifications (user_id, kind, title, body, data)
  values (p_user, p_kind, p_title, p_body, p_data);
$$;

create table public.payments (
  id           uuid primary key default gen_random_uuid(),
  booking_id   uuid references public.bookings (id),
  order_id     uuid,    -- FK added in the store migration
  payer_id     uuid not null references public.profiles (id),
  method       public.payment_method not null,
  -- 'mock' for now; 'esewa' / 'khalti' when real providers are added.
  provider     text not null default 'mock',
  provider_ref text,
  amount       int not null check (amount >= 0),
  status       public.payment_status not null default 'pending',
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  check (booking_id is not null or order_id is not null)
);
create index payments_booking_idx on public.payments (booking_id);
create trigger payments_updated_at before update on public.payments
  for each row execute function public.set_updated_at();

create table public.payouts (
  id              uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (id),
  period_start    date not null,
  period_end      date not null,
  gross           int not null,
  commission      int not null,
  net             int not null,
  paid_at         timestamptz,       -- set by admin ("mark as paid", mock)
  paid_by         uuid references public.profiles (id),
  created_at      timestamptz not null default now(),
  check (net = gross - commission)
);
create index payouts_pro_idx on public.payouts (professional_id, period_start desc);
