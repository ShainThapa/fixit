-- =============================================================================
-- Rewards, referrals, promo codes, store.
-- =============================================================================

create type public.order_status as enum ('placed', 'packed', 'out_for_delivery', 'delivered', 'cancelled');
create type public.promo_kind as enum ('percent', 'fixed');

-- Configurable point rules, e.g. booking_completed = 1 point per NPR 100.
create table public.reward_rules (
  key         text primary key,   -- booking_completed, verified_review, referral
  points      int not null,
  per_amount  int,                -- e.g. 100 => points per NPR 100
  description text,
  updated_at  timestamptz not null default now()
);
create trigger reward_rules_updated_at before update on public.reward_rules
  for each row execute function public.set_updated_at();

-- Append-only ledger. Balance = sum(points).
create table public.reward_ledger (
  id         bigint generated always as identity primary key,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  points     int not null,        -- negative when redeemed
  reason     text not null,
  booking_id uuid references public.bookings (id),
  created_at timestamptz not null default now()
);
create index reward_ledger_user_idx on public.reward_ledger (user_id);

create table public.referrals (
  id          uuid primary key default gen_random_uuid(),
  referrer_id uuid not null references public.profiles (id) on delete cascade,
  referee_id  uuid not null unique references public.profiles (id) on delete cascade,
  rewarded_at timestamptz,
  created_at  timestamptz not null default now(),
  check (referrer_id <> referee_id)
);

create table public.promo_codes (
  code        text primary key check (code = upper(code)),
  kind        public.promo_kind not null,
  amount      int not null check (amount > 0),
  max_discount int,
  usage_limit int,
  used_count  int not null default 0,
  expires_at  timestamptz,
  active      boolean not null default true,
  created_at  timestamptz not null default now(),
  check (kind <> 'percent' or amount <= 100)
);

create table public.product_categories (
  id         serial primary key,
  name       text not null unique,
  name_ne    text,
  sort_order int not null default 0
);

create table public.products (
  id          uuid primary key default gen_random_uuid(),
  category_id int not null references public.product_categories (id),
  name        text not null,
  name_ne     text,
  description text,
  image_path  text,
  price       int not null check (price >= 0),
  stock       int not null default 0 check (stock >= 0),
  low_stock_at int not null default 5,
  active      boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index products_category_idx on public.products (category_id);
create trigger products_updated_at before update on public.products
  for each row execute function public.set_updated_at();

alter table public.record_parts
  add constraint record_parts_product_fk foreign key (product_id) references public.products (id);

create table public.carts (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null unique references public.profiles (id) on delete cascade,
  updated_at timestamptz not null default now()
);

create table public.cart_items (
  cart_id    uuid not null references public.carts (id) on delete cascade,
  product_id uuid not null references public.products (id),
  qty        int not null check (qty between 1 and 50),
  -- "Add to my job": the professional brings this part to the booking.
  booking_id uuid references public.bookings (id),
  primary key (cart_id, product_id)
);

create table public.orders (
  id              uuid primary key default gen_random_uuid(),
  ref             text not null unique default 'OR-' || upper(substr(md5(gen_random_uuid()::text), 1, 8)),
  user_id         uuid not null references public.profiles (id),
  status          public.order_status not null default 'placed',
  payment_method  public.payment_method not null default 'cash',
  subtotal        int not null check (subtotal >= 0),
  points_redeemed int not null default 0 check (points_redeemed >= 0),
  discount        int not null default 0 check (discount >= 0),
  total           int not null check (total >= 0),
  booking_id      uuid references public.bookings (id),
  promo_code      text references public.promo_codes (code),
  delivery_address_id uuid references public.addresses (id),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);
create index orders_user_idx on public.orders (user_id, created_at desc);
create trigger orders_updated_at before update on public.orders
  for each row execute function public.set_updated_at();

alter table public.payments
  add constraint payments_order_fk foreign key (order_id) references public.orders (id);

create table public.order_items (
  order_id   uuid not null references public.orders (id) on delete cascade,
  product_id uuid not null references public.products (id),
  name       text not null,   -- snapshot
  qty        int not null check (qty > 0),
  unit_price int not null check (unit_price >= 0),
  primary key (order_id, product_id)
);
