-- =============================================================================
-- Fixit core: enums, helper functions, profiles, areas, catalogue, settings,
-- audit log.
-- =============================================================================

create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------- enums ------
create type public.user_role as enum ('customer', 'professional', 'admin', 'super_admin');
create type public.account_status as enum ('active', 'suspended', 'deleted');
create type public.district as enum ('kathmandu', 'lalitpur', 'bhaktapur');

-- ------------------------------------------------------ updated_at trigger ---
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------- profiles ---
-- One row per auth user. `role` and `status` are protected (see
-- protect_profile_columns): users can't promote themselves.
create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  role          public.user_role not null default 'customer',
  full_name     text not null default '' check (char_length(full_name) <= 120),
  phone         text check (phone is null or phone ~ '^\+9779[78][0-9]{8}$'),
  avatar_url    text,
  language      text not null default 'en' check (language in ('en', 'ne')),
  status        public.account_status not null default 'active',
  referral_code text unique,
  onboarded_at  timestamptz,
  deleted_at    timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index profiles_role_idx on public.profiles (role);
create trigger profiles_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------ role helper funcs ----
-- SECURITY DEFINER so RLS policies can call them without recursing into the
-- profiles policies themselves. `stable` lets Postgres cache them per query.
create or replace function public.current_user_role()
returns public.user_role
language sql
stable
security definer
set search_path = ''
as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select role in ('admin', 'super_admin') and status = 'active'
       from public.profiles where id = auth.uid()),
    false);
$$;

create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select role = 'super_admin' and status = 'active'
       from public.profiles where id = auth.uid()),
    false);
$$;

-- Users may edit their own name/phone/avatar/language, but never role/status.
-- Admins may change status; only super admins may change role.
create or replace function public.protect_profile_columns()
returns trigger
language plpgsql
as $$
begin
  -- Trusted paths: service role / SQL editor (no JWT), and our own
  -- SECURITY DEFINER functions, which set app.bypass_protect for one
  -- transaction (see complete_onboarding).
  if auth.uid() is null
     or coalesce(current_setting('app.bypass_protect', true), '') = 'on' then
    return new;
  end if;
  if new.role is distinct from old.role and not public.is_super_admin() then
    raise exception 'Only a super admin can change roles' using errcode = '42501';
  end if;
  if new.status is distinct from old.status and not public.is_admin() then
    raise exception 'Only an admin can change account status' using errcode = '42501';
  end if;
  if new.onboarded_at is distinct from old.onboarded_at and not public.is_admin() then
    raise exception 'onboarded_at is set by complete_onboarding()' using errcode = '42501';
  end if;
  return new;
end;
$$;
create trigger profiles_protect before update on public.profiles
  for each row execute function public.protect_profile_columns();

-- Create a profile for every new auth user. The role picked in the app
-- ("I need a service" / "I provide services") arrives as sign-up metadata;
-- anything other than customer/professional is ignored.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  requested text := new.raw_user_meta_data ->> 'role';
begin
  insert into public.profiles (id, role, full_name, referral_code)
  values (
    new.id,
    case when requested = 'professional' then 'professional'::public.user_role
         else 'customer'::public.user_role end,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', ''),
    upper(substr(replace(new.id::text, '-', ''), 1, 8))
  );
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ----------------------------------------------------------- service areas ---
create table public.service_areas (
  id         serial primary key,
  district   public.district not null,
  name       text not null,
  name_ne    text,
  lat        double precision,
  lng        double precision,
  active     boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (district, name)
);
create trigger service_areas_updated_at before update on public.service_areas
  for each row execute function public.set_updated_at();

-- --------------------------------------------------------------- addresses ---
create table public.addresses (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.profiles (id) on delete cascade,
  label      text not null default 'Home',
  district   public.district not null,
  area_id    int references public.service_areas (id),
  ward_tole  text not null check (char_length(ward_tole) between 1 and 120),
  -- Required: Nepali addresses rely on landmarks.
  landmark   text not null check (char_length(landmark) between 3 and 160),
  lat        double precision check (lat is null or lat between 26 and 31),
  lng        double precision check (lng is null or lng between 80 and 89),
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index addresses_user_idx on public.addresses (user_id);
-- At most one default address per user.
create unique index addresses_one_default on public.addresses (user_id) where is_default;
create trigger addresses_updated_at before update on public.addresses
  for each row execute function public.set_updated_at();

-- --------------------------------------------------------------- catalogue ---
create table public.categories (
  id         serial primary key,
  slug       text not null unique,
  name       text not null,
  name_ne    text,
  icon       text not null default 'home_repair_service',
  sort_order int not null default 0,
  active     boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger categories_updated_at before update on public.categories
  for each row execute function public.set_updated_at();

create table public.services (
  id                    serial primary key,
  category_id           int not null references public.categories (id) on delete cascade,
  name                  text not null,
  name_ne               text,
  price_min             int not null check (price_min >= 0),
  price_max             int not null,
  -- Price when a Fixit Team professional does the job (null = same range).
  fixit_team_price      int,
  default_warranty_days int not null default 30 check (default_warranty_days >= 0),
  quick_chips           text[] not null default '{}',
  sort_order            int not null default 0,
  active                boolean not null default true,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  check (price_max >= price_min),
  unique (category_id, name)
);
create index services_category_idx on public.services (category_id);
create trigger services_updated_at before update on public.services
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------ app settings ---
-- Key/value settings the admin can change without a release.
create table public.app_settings (
  key        text primary key,
  value      jsonb not null,
  description text,
  updated_by uuid references public.profiles (id),
  updated_at timestamptz not null default now()
);
create trigger app_settings_updated_at before update on public.app_settings
  for each row execute function public.set_updated_at();

create or replace function public.setting(p_key text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select value from public.app_settings where key = p_key;
$$;

-- --------------------------------------------------------------- audit log ---
create table public.audit_logs (
  id          bigint generated always as identity primary key,
  actor_id    uuid references public.profiles (id),
  action      text not null,
  entity_type text not null,
  entity_id   text,
  details     jsonb not null default '{}',
  created_at  timestamptz not null default now()
);
create index audit_logs_created_idx on public.audit_logs (created_at desc);
create index audit_logs_entity_idx on public.audit_logs (entity_type, entity_id);

create or replace function public.write_audit(
  p_action text, p_entity_type text, p_entity_id text, p_details jsonb default '{}'
)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.audit_logs (actor_id, action, entity_type, entity_id, details)
  values (auth.uid(), p_action, p_entity_type, p_entity_id, p_details);
$$;
