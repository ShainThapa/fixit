-- =============================================================================
-- Row Level Security.
--
-- Rules of thumb:
--   * RLS is enabled on EVERY table; no table is readable unless a policy says so.
--   * Customers see only their own data.
--   * Pros see bookings only when offered to them (pending offer) or assigned.
--     The exact address (booking_addresses) only once assigned.
--   * Admins (role admin/super_admin, status active) see everything.
--   * Multi-step writes (create booking, complete job, ...) go through
--     SECURITY DEFINER functions, so tables often have no INSERT policy.
-- =============================================================================

-- ------------------------------------------------------- booking helpers -----
-- SECURITY DEFINER so a bookings policy can be used from other tables'
-- policies without re-checking bookings RLS (avoids infinite recursion).
create or replace function public.is_booking_customer(p_booking uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bookings where id = p_booking and customer_id = auth.uid());
$$;

create or replace function public.is_booking_pro(p_booking uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bookings where id = p_booking and pro_id = auth.uid());
$$;

create or replace function public.has_pending_offer(p_booking uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.booking_request_offers
    where booking_id = p_booking and professional_id = auth.uid()
      and status = 'pending' and expires_at > now());
$$;

create or replace function public.is_booking_party(p_booking uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select public.is_booking_customer(p_booking) or public.is_booking_pro(p_booking);
$$;

-- True when the current user and p_other share a booking (so each can see the
-- other's name/photo on the booking screen).
create or replace function public.shares_booking_with(p_other uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.bookings b
    where (b.customer_id = auth.uid() and b.pro_id = p_other)
       or (b.pro_id = auth.uid() and b.customer_id = p_other))
  or exists (
    select 1 from public.booking_request_offers o
    join public.bookings b on b.id = o.booking_id
    where o.professional_id = auth.uid() and b.customer_id = p_other and o.status = 'pending');
$$;

create or replace function public.is_approved_pro(p_user uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.professionals where id = p_user and verification_status = 'approved');
$$;

-- ------------------------------------------------ enable RLS everywhere ------
do $$
declare t record;
begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t.tablename);
  end loop;
end $$;

-- ------------------------------------------------------------- profiles ------
create policy "profiles: read own" on public.profiles
  for select using (id = auth.uid());
create policy "profiles: read approved pros" on public.profiles
  for select to authenticated using (public.is_approved_pro(id));
create policy "profiles: read booking counterpart" on public.profiles
  for select to authenticated using (public.shares_booking_with(id));
create policy "profiles: admin read" on public.profiles
  for select using (public.is_admin());
-- Column protection is done by the protect_profile_columns trigger.
create policy "profiles: update own" on public.profiles
  for update using (id = auth.uid()) with check (id = auth.uid());
create policy "profiles: admin update" on public.profiles
  for update using (public.is_admin());

-- ---------------------------------------------------- public catalogue -------
-- Anyone (even signed out) may browse areas, categories and services.
create policy "service_areas: read" on public.service_areas for select using (true);
create policy "service_areas: admin write" on public.service_areas for all
  using (public.is_admin()) with check (public.is_admin());
create policy "categories: read" on public.categories for select using (true);
create policy "categories: admin write" on public.categories for all
  using (public.is_admin()) with check (public.is_admin());
create policy "services: read" on public.services for select using (true);
create policy "services: admin write" on public.services for all
  using (public.is_admin()) with check (public.is_admin());
create policy "public_holidays: read" on public.public_holidays for select using (true);
create policy "public_holidays: admin write" on public.public_holidays for all
  using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------- settings ---------
create policy "app_settings: read" on public.app_settings for select to authenticated using (true);
create policy "app_settings: admin write" on public.app_settings for all
  using (public.is_admin()) with check (public.is_admin());
create policy "audit_logs: admin read" on public.audit_logs for select using (public.is_admin());
-- (Inserts only via write_audit(), a SECURITY DEFINER function.)

-- ---------------------------------------------------------- addresses --------
create policy "addresses: own" on public.addresses for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "addresses: admin read" on public.addresses for select using (public.is_admin());

-- ------------------------------------------------------ professionals --------
create policy "professionals: read approved" on public.professionals
  for select to authenticated using (verification_status = 'approved');
create policy "professionals: read own" on public.professionals
  for select using (id = auth.uid());
create policy "professionals: update own" on public.professionals
  for update using (id = auth.uid()) with check (id = auth.uid());
create policy "professionals: admin" on public.professionals for all
  using (public.is_admin()) with check (public.is_admin());

create policy "professional_skills: read" on public.professional_skills
  for select to authenticated using (true);
create policy "professional_skills: own" on public.professional_skills for all
  using (professional_id = auth.uid()) with check (professional_id = auth.uid());
create policy "professional_skills: admin" on public.professional_skills for all
  using (public.is_admin()) with check (public.is_admin());

create policy "professional_areas: read" on public.professional_areas
  for select to authenticated using (true);
create policy "professional_areas: own" on public.professional_areas for all
  using (professional_id = auth.uid()) with check (professional_id = auth.uid());
create policy "professional_areas: admin" on public.professional_areas for all
  using (public.is_admin()) with check (public.is_admin());

-- Documents: owner + admin only (files are in a private bucket too).
create policy "verification_documents: own" on public.verification_documents for all
  using (professional_id = auth.uid()) with check (professional_id = auth.uid());
create policy "verification_documents: admin" on public.verification_documents for all
  using (public.is_admin()) with check (public.is_admin());

-- Badges are public (transparent verification) but only staff set them.
create policy "verification_badges: read" on public.verification_badges
  for select to authenticated using (true);
create policy "verification_badges: admin write" on public.verification_badges for all
  using (public.is_admin()) with check (public.is_admin());

-- Availability: pros manage their own; slot calculation runs as definer.
create policy "availability_rules: own" on public.availability_rules for all
  using (professional_id = auth.uid()) with check (professional_id = auth.uid());
create policy "availability_rules: admin" on public.availability_rules for all
  using (public.is_admin()) with check (public.is_admin());
create policy "availability_exceptions: own" on public.availability_exceptions for all
  using (professional_id = auth.uid()) with check (professional_id = auth.uid());
create policy "availability_exceptions: admin" on public.availability_exceptions for all
  using (public.is_admin()) with check (public.is_admin());

-- Fixit Team shifts: set by admin, readable by the staff member.
create policy "staff_shifts: read own" on public.staff_shifts
  for select using (professional_id = auth.uid());
create policy "staff_shifts: admin" on public.staff_shifts for all
  using (public.is_admin()) with check (public.is_admin());

-- ------------------------------------------------------------ bookings -------
-- Created and changed through functions (create_booking, respond_to_offer,
-- update_booking_status) so there are no client INSERT/UPDATE policies.
create policy "bookings: customer read" on public.bookings
  for select using (customer_id = auth.uid());
create policy "bookings: pro read assigned" on public.bookings
  for select using (pro_id = auth.uid());
create policy "bookings: pro read offered" on public.bookings
  for select using (public.has_pending_offer(id));
create policy "bookings: admin" on public.bookings for all
  using (public.is_admin()) with check (public.is_admin());

-- Exact address: customer, the ASSIGNED pro (not one who is only offered), admin.
create policy "booking_addresses: customer" on public.booking_addresses
  for select using (public.is_booking_customer(booking_id));
create policy "booking_addresses: assigned pro" on public.booking_addresses
  for select using (public.is_booking_pro(booking_id));
create policy "booking_addresses: admin" on public.booking_addresses
  for select using (public.is_admin());

create policy "booking_photos: parties read" on public.booking_photos
  for select using (public.is_booking_party(booking_id) or public.has_pending_offer(booking_id));
create policy "booking_photos: customer add" on public.booking_photos
  for insert with check (public.is_booking_customer(booking_id));
create policy "booking_photos: admin" on public.booking_photos
  for select using (public.is_admin());

create policy "booking_status_events: parties read" on public.booking_status_events
  for select using (public.is_booking_party(booking_id) or public.is_admin());

create policy "offers: pro read own" on public.booking_request_offers
  for select using (professional_id = auth.uid());
create policy "offers: admin" on public.booking_request_offers
  for select using (public.is_admin());

create policy "dispatch: pro read own" on public.dispatch_assignments
  for select using (professional_id = auth.uid());
create policy "dispatch: admin" on public.dispatch_assignments
  for select using (public.is_admin());

-- Live location: the pro writes their own row (a trigger checks on_the_way);
-- the booking's customer reads it.
create policy "pro_locations: pro write" on public.pro_locations for all
  using (professional_id = auth.uid()) with check (professional_id = auth.uid());
create policy "pro_locations: customer read" on public.pro_locations
  for select using (public.is_booking_customer(booking_id));
create policy "pro_locations: admin read" on public.pro_locations
  for select using (public.is_admin());

-- ------------------------------------------------------ records & claims -----
create policy "service_records: customer" on public.service_records
  for select using (customer_id = auth.uid());
create policy "service_records: pro" on public.service_records
  for select using (professional_id = auth.uid());
create policy "service_records: admin" on public.service_records
  for select using (public.is_admin());

create policy "record_parts: read" on public.record_parts for select using (
  exists (select 1 from public.service_records r where r.id = record_id));  -- inherits records RLS
create policy "record_photos: read" on public.record_photos for select using (
  exists (select 1 from public.service_records r where r.id = record_id));

create policy "warranty_claims: customer read" on public.warranty_claims
  for select using (customer_id = auth.uid());
create policy "warranty_claims: pro read" on public.warranty_claims
  for select using (professional_id = auth.uid());
create policy "warranty_claims: admin" on public.warranty_claims for all
  using (public.is_admin()) with check (public.is_admin());

create policy "disputes: parties read" on public.disputes
  for select using (public.is_booking_party(booking_id));
create policy "disputes: admin" on public.disputes for all
  using (public.is_admin()) with check (public.is_admin());

-- Reviews of pros are public. Pro-to-customer ratings are admin-only.
create policy "reviews: read pro reviews" on public.reviews
  for select to authenticated using (direction = 'customer_to_pro');
create policy "reviews: read own written" on public.reviews
  for select using (reviewer_id = auth.uid());
create policy "reviews: admin" on public.reviews
  for select using (public.is_admin());
create policy "reviews: write own" on public.reviews for insert with check (
  reviewer_id = auth.uid()
  and (
    (direction = 'customer_to_pro' and public.is_booking_customer(booking_id))
    or (direction = 'pro_to_customer' and public.is_booking_pro(booking_id))
  ));

-- ------------------------------------------------------- chat & notifs -------
create policy "conversations: participants" on public.conversations
  for select using (customer_id = auth.uid() or pro_id = auth.uid());
-- Admin can read a chat only while a dispute is open on that booking.
create policy "conversations: admin during dispute" on public.conversations
  for select using (public.is_admin() and exists (
    select 1 from public.disputes d where d.booking_id = conversations.booking_id and d.status <> 'resolved'));

create policy "messages: participants read" on public.messages for select using (
  exists (select 1 from public.conversations c where c.id = conversation_id));  -- inherits conversations RLS
create policy "messages: participants send" on public.messages for insert with check (
  sender_id = auth.uid()
  and exists (
    select 1 from public.conversations c
    where c.id = conversation_id and c.closed_at is null
      and (c.customer_id = auth.uid() or c.pro_id = auth.uid())));
-- Recipients mark messages read (read receipts).
create policy "messages: mark read" on public.messages for update using (
  sender_id <> auth.uid()
  and exists (
    select 1 from public.conversations c
    where c.id = conversation_id and (c.customer_id = auth.uid() or c.pro_id = auth.uid())));

create policy "notifications: own read" on public.notifications
  for select using (user_id = auth.uid());
create policy "notifications: own mark read" on public.notifications
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

-- ------------------------------------------------------------ payments -------
create policy "payments: payer" on public.payments for select using (payer_id = auth.uid());
create policy "payments: booking pro" on public.payments
  for select using (booking_id is not null and public.is_booking_pro(booking_id));
create policy "payments: admin" on public.payments for all
  using (public.is_admin()) with check (public.is_admin());

create policy "payouts: pro" on public.payouts for select using (professional_id = auth.uid());
create policy "payouts: admin" on public.payouts for all
  using (public.is_admin()) with check (public.is_admin());

-- ------------------------------------------------------------- rewards -------
create policy "reward_rules: read" on public.reward_rules for select to authenticated using (true);
create policy "reward_rules: admin" on public.reward_rules for all
  using (public.is_admin()) with check (public.is_admin());
create policy "reward_ledger: own" on public.reward_ledger for select using (user_id = auth.uid());
create policy "reward_ledger: admin" on public.reward_ledger for select using (public.is_admin());
create policy "referrals: own" on public.referrals
  for select using (referrer_id = auth.uid() or referee_id = auth.uid());
create policy "referrals: admin" on public.referrals for select using (public.is_admin());
create policy "promo_codes: read active" on public.promo_codes
  for select to authenticated using (active and (expires_at is null or expires_at > now()));
create policy "promo_codes: admin" on public.promo_codes for all
  using (public.is_admin()) with check (public.is_admin());

-- --------------------------------------------------------------- store -------
create policy "product_categories: read" on public.product_categories for select using (true);
create policy "product_categories: admin" on public.product_categories for all
  using (public.is_admin()) with check (public.is_admin());
create policy "products: read" on public.products for select using (active or public.is_admin());
create policy "products: admin" on public.products for all
  using (public.is_admin()) with check (public.is_admin());

create policy "carts: own" on public.carts for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "cart_items: own" on public.cart_items for all
  using (exists (select 1 from public.carts c where c.id = cart_id and c.user_id = auth.uid()))
  with check (exists (select 1 from public.carts c where c.id = cart_id and c.user_id = auth.uid()));

create policy "orders: own read" on public.orders for select using (user_id = auth.uid());
create policy "orders: admin" on public.orders for all
  using (public.is_admin()) with check (public.is_admin());
create policy "order_items: read" on public.order_items for select using (
  exists (select 1 from public.orders o where o.id = order_id));  -- inherits orders RLS

-- ---------------------------------------------------------- user study -------
-- Devices log results while signed in as any demo user; only admins read.
create policy "study_sessions: insert" on public.study_sessions
  for insert to authenticated with check (true);
create policy "study_sessions: update own" on public.study_sessions
  for update to authenticated using (facilitator_id = auth.uid());
create policy "study_sessions: admin" on public.study_sessions for all
  using (public.is_admin()) with check (public.is_admin());
create policy "study_task_results: insert" on public.study_task_results
  for insert to authenticated with check (true);
create policy "study_task_results: admin" on public.study_task_results for all
  using (public.is_admin()) with check (public.is_admin());
create policy "study_sus: insert" on public.study_sus_responses
  for insert to authenticated with check (true);
create policy "study_sus: admin" on public.study_sus_responses for all
  using (public.is_admin()) with check (public.is_admin());
create policy "study_feedback: insert" on public.study_feedback
  for insert to authenticated with check (true);
create policy "study_feedback: admin" on public.study_feedback for all
  using (public.is_admin()) with check (public.is_admin());

-- ------------------------------------------------------------ realtime -------
-- Tables the apps subscribe to. RLS still applies to realtime events.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table
      public.bookings, public.booking_status_events, public.booking_request_offers,
      public.pro_locations, public.messages, public.notifications, public.warranty_claims;
  end if;
end $$;
