-- =============================================================================
-- Professionals: profile, skills, areas, verification, availability, Fixit
-- Team shifts.
-- =============================================================================

create type public.verification_status as enum ('draft', 'pending', 'approved', 'needs_info', 'rejected');
create type public.pro_type as enum ('independent', 'fixit_team');
create type public.badge_type as enum ('id_verified', 'trade_certified', 'police_cleared', 'background_checked');
create type public.document_type as enum (
  'citizenship_front', 'citizenship_back', 'trade_certificate', 'police_clearance', 'selfie'
);

create table public.professionals (
  id                  uuid primary key references public.profiles (id) on delete cascade,
  pro_type            public.pro_type not null default 'independent',
  bio                 text check (char_length(bio) <= 1000),
  experience_years    int not null default 0 check (experience_years between 0 and 60),
  verification_status public.verification_status not null default 'draft',
  verification_note   text,          -- admin's reason for needs_info / rejected
  verified_at         timestamptz,
  rating_avg          numeric(3, 2) not null default 0 check (rating_avg between 0 and 5),
  rating_count        int not null default 0,
  jobs_completed      int not null default 0,
  acceptance_rate     numeric(5, 2) not null default 100,
  online              boolean not null default false,
  -- Base location used for distance ranking.
  base_area_id        int references public.service_areas (id),
  warranty_policy     text,
  travel_buffer_min   int not null default 30 check (travel_buffer_min between 0 and 180),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);
create index professionals_status_idx on public.professionals (verification_status, pro_type);
create trigger professionals_updated_at before update on public.professionals
  for each row execute function public.set_updated_at();

-- Pros may edit bio/online/etc., but not their own verification or stats.
create or replace function public.protect_professional_columns()
returns trigger
language plpgsql
as $$
begin
  if auth.uid() is null
     or coalesce(current_setting('app.bypass_protect', true), '') = 'on'
     or public.is_admin() then
    return new;
  end if;
  if new.verification_status is distinct from old.verification_status then
    -- The only self-service move: submitting (draft/needs_info -> pending).
    if not (old.verification_status in ('draft', 'needs_info') and new.verification_status = 'pending') then
      raise exception 'Verification status is set by Fixit staff' using errcode = '42501';
    end if;
  end if;
  if new.pro_type is distinct from old.pro_type
     or new.verified_at is distinct from old.verified_at
     or new.verification_note is distinct from old.verification_note
     or new.rating_avg is distinct from old.rating_avg
     or new.rating_count is distinct from old.rating_count
     or new.jobs_completed is distinct from old.jobs_completed
     or new.acceptance_rate is distinct from old.acceptance_rate then
    raise exception 'These fields are managed by Fixit' using errcode = '42501';
  end if;
  return new;
end;
$$;
create trigger professionals_protect before update on public.professionals
  for each row execute function public.protect_professional_columns();

create table public.professional_skills (
  professional_id uuid not null references public.professionals (id) on delete cascade,
  category_id     int not null references public.categories (id) on delete cascade,
  service_id      int references public.services (id) on delete cascade,
  created_at      timestamptz not null default now(),
  primary key (professional_id, category_id)
);
create index professional_skills_category_idx on public.professional_skills (category_id);

create table public.professional_areas (
  professional_id uuid not null references public.professionals (id) on delete cascade,
  area_id         int not null references public.service_areas (id) on delete cascade,
  created_at      timestamptz not null default now(),
  primary key (professional_id, area_id)
);
create index professional_areas_area_idx on public.professional_areas (area_id);

-- Files live in the private `verification-docs` bucket; this stores the path.
create table public.verification_documents (
  id              uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (id) on delete cascade,
  doc_type        public.document_type not null,
  storage_path    text not null,
  uploaded_at     timestamptz not null default now(),
  reviewed_by     uuid references public.profiles (id),
  reviewed_at     timestamptz,
  unique (professional_id, doc_type)
);

-- Shown to customers: what was checked, and when (transparent verification).
create table public.verification_badges (
  professional_id uuid not null references public.professionals (id) on delete cascade,
  badge           public.badge_type not null,
  checked_at      timestamptz not null default now(),
  checked_by      uuid references public.profiles (id),
  reference_no    text,   -- e.g. last 4 digits of citizenship no.
  primary key (professional_id, badge)
);

-- Weekly pattern. weekday: 0 = Sunday ... 6 = Saturday (Postgres `dow`).
-- Several rows per weekday = several time ranges that day.
create table public.availability_rules (
  id               uuid primary key default gen_random_uuid(),
  professional_id  uuid not null references public.professionals (id) on delete cascade,
  weekday          smallint not null check (weekday between 0 and 6),
  start_time       time not null,
  end_time         time not null,
  max_bookings_day smallint not null default 4 check (max_bookings_day between 1 and 20),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  check (end_time > start_time)
);
create index availability_rules_pro_idx on public.availability_rules (professional_id, weekday);
create trigger availability_rules_updated_at before update on public.availability_rules
  for each row execute function public.set_updated_at();

-- Days off and holidays (e.g. Dashain, Tihar).
create table public.availability_exceptions (
  id              uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (id) on delete cascade,
  day             date not null,
  reason          text,
  created_at      timestamptz not null default now(),
  unique (professional_id, day)
);

-- Fixit Team shifts are set by the admin (not self-service).
create table public.staff_shifts (
  id              uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (id) on delete cascade,
  weekday         smallint not null check (weekday between 0 and 6),
  start_time      time not null,
  end_time        time not null,
  created_by      uuid references public.profiles (id),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  check (end_time > start_time)
);
create index staff_shifts_pro_idx on public.staff_shifts (professional_id, weekday);
create trigger staff_shifts_updated_at before update on public.staff_shifts
  for each row execute function public.set_updated_at();

-- Suggested public holidays a pro can add as days off (section 4.3).
create table public.public_holidays (
  day     date primary key,
  name    text not null,
  name_ne text
);
