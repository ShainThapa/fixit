-- =============================================================================
-- Admin console: dashboard, verification, people, bookings, dispatch,
-- claims & disputes, payouts, broadcasts, roles, and an audit trail of
-- every admin change.
--
-- Every function checks is_admin() (or is_super_admin()) itself, so calling
-- them from a non-admin account fails even though they are SECURITY DEFINER.
-- =============================================================================

create or replace function public.require_admin()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Fixit admin only' using errcode = '42501';
  end if;
end;
$$;

create or replace function public.require_super_admin()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.is_super_admin() then
    raise exception 'Super admin only' using errcode = '42501';
  end if;
end;
$$;

-- ------------------------------------------------------------ audit trail ----
-- Direct admin edits (catalogue, store, promos, settings, shifts, ...) are
-- logged by this trigger; functions below log their own actions.
create or replace function public.audit_admin_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  rec jsonb := case when tg_op = 'DELETE' then to_jsonb(old) else to_jsonb(new) end;
  changed jsonb := '{}';
  k text;
begin
  if auth.uid() is null or not public.is_admin() then
    return coalesce(new, old);
  end if;
  if tg_op = 'UPDATE' then
    for k in select jsonb_object_keys(to_jsonb(new)) loop
      if k <> 'updated_at' and to_jsonb(new) -> k is distinct from to_jsonb(old) -> k then
        changed := changed || jsonb_build_object(k, jsonb_build_object('from', to_jsonb(old) -> k, 'to', to_jsonb(new) -> k));
      end if;
    end loop;
    if changed = '{}' then
      return new;
    end if;
  end if;
  insert into public.audit_logs (actor_id, action, entity_type, entity_id, details)
  values (auth.uid(), lower(tg_op), tg_table_name,
          coalesce(rec ->> 'id', rec ->> 'code', rec ->> 'key'),
          case when tg_op = 'UPDATE' then changed else rec end);
  return coalesce(new, old);
end;
$$;

do $$
declare t text;
begin
  foreach t in array array[
    'categories', 'services', 'service_areas', 'products', 'product_categories', 'promo_codes',
    'reward_rules', 'reward_catalog', 'faqs', 'app_settings', 'staff_shifts', 'orders',
    'professionals', 'profiles', 'professional_skills', 'professional_areas'
  ] loop
    execute format(
      'create trigger %I after insert or update or delete on public.%I
         for each row execute function public.audit_admin_change()', t || '_audit', t);
  end loop;
end $$;

-- Settings and admin roles are super-admin only (spec section 5).
drop policy if exists "app_settings: admin write" on public.app_settings;
create policy "app_settings: super admin write" on public.app_settings for all
  using (public.is_super_admin()) with check (public.is_super_admin());

-- ------------------------------------------------------------- dashboard -----
create or replace function public.admin_dashboard()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  today date := (now() at time zone 'Asia/Kathmandu')::date;
  result jsonb;
begin
  perform public.require_admin();
  with b as (select * from public.bookings),
  week as (select * from b where created_at > now() - interval '7 days'),
  recs as (select * from public.service_records)
  select jsonb_build_object(
    'customers', (select count(*) from public.profiles where role = 'customer' and status <> 'deleted'),
    'verified_pros', (select count(*) from public.professionals where verification_status = 'approved'),
    'pending_verifications', (select count(*) from public.professionals where verification_status = 'pending'),
    'active_pros', (select count(*) from public.professionals where verification_status = 'approved' and online),
    'active_bookings', (select count(*) from b where status in ('requested', 'awaiting_dispatch', 'accepted', 'on_the_way', 'arrived', 'in_progress')),
    'bookings_today', (select count(*) from b where (created_at at time zone 'Asia/Kathmandu')::date = today),
    'bookings_week', (select count(*) from week),
    'completion_rate', (select round(100.0 * count(*) filter (where status in ('completed', 'closed'))
                                      / nullif(count(*) filter (where status in ('completed', 'closed', 'cancelled_by_customer', 'cancelled_by_pro')), 0), 1) from b),
    'cancellation_rate', (select round(100.0 * count(*) filter (where status in ('cancelled_by_customer', 'cancelled_by_pro'))
                                        / nullif(count(*), 0), 1) from b),
    'avg_rating', (select round(avg(rating)::numeric, 2) from public.reviews where direction = 'customer_to_pro'),
    'gmv_30d', (select coalesce(sum(total), 0) from recs where completed_at > now() - interval '30 days')
               + (select coalesce(sum(total), 0) from public.orders where status <> 'cancelled' and created_at > now() - interval '30 days'),
    'open_claims', (select count(*) from public.warranty_claims where status in ('submitted', 'escalated', 'accepted', 'revisit_scheduled')),
    'escalated_claims', (select count(*) from public.warranty_claims where status = 'escalated'),
    'open_disputes', (select count(*) from public.disputes where status <> 'resolved'),
    'awaiting_dispatch', (select count(*) from b where status = 'awaiting_dispatch'),
    'fallback_rate', (select round(100.0 * count(*) filter (where fulfilment_type = 'fixit_team') / nullif(count(*), 0), 1) from b),
    'fallback_reasons', coalesce((select jsonb_object_agg(fallback_reason, n) from (
        select fallback_reason, count(*) n from b where fallback_reason is not null group by fallback_reason) t), '{}'),
    'avg_dispatch_minutes', (select round(avg(extract(epoch from (d.assigned_at - b2.created_at)) / 60)::numeric, 1)
                               from public.dispatch_assignments d join public.bookings b2 on b2.id = d.booking_id),
    'per_day', coalesce((select jsonb_agg(jsonb_build_object('day', d, 'bookings', (
        select count(*) from b where (b.created_at at time zone 'Asia/Kathmandu')::date = d)) order by d)
        from generate_series(today - 13, today, interval '1 day') g(d0), lateral (select g.d0::date d) x), '[]'),
    'by_category', coalesce((select jsonb_agg(x order by (x ->> 'bookings')::int desc) from (
        select jsonb_build_object('name', c.name, 'icon', c.icon, 'bookings', count(b.id)) x
          from public.categories c
          left join public.services s on s.category_id = c.id
          left join b on b.service_id = s.id
         group by c.id) t), '[]'),
    'by_status', coalesce((select jsonb_object_agg(status, n) from (select status, count(*) n from b group by status) t), '{}'),
    'top_areas', coalesce((select jsonb_agg(x) from (
        select jsonb_build_object('name', a.name, 'district', a.district, 'bookings', count(*),
                                  'fixit_team', count(*) filter (where b.fulfilment_type = 'fixit_team')) x
          from b join public.service_areas a on a.id = b.area_id
         group by a.id order by count(*) desc limit 8) t), '[]'),
    'low_stock', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'name', name, 'stock', stock) order by stock)
                             from public.products where active and stock <= low_stock_at), '[]'),
    'pending_pros', coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'name', pr.full_name, 'since', p.updated_at)) from (
        select * from public.professionals where verification_status = 'pending' order by updated_at limit 5) p
        join public.profiles pr on pr.id = p.id), '[]'),
    'activity', coalesce((select jsonb_agg(x order by x ->> 'at' desc) from (
        (select jsonb_build_object('kind', 'booking', 'title', s.name || ' · ' || e.to_status, 'subtitle', bk.ref,
                                   'at', e.created_at) x
           from public.booking_status_events e
           join public.bookings bk on bk.id = e.booking_id
           join public.services s on s.id = bk.service_id
          order by e.created_at desc limit 8)
        union all
        (select jsonb_build_object('kind', 'record', 'title', s.name || ' completed', 'subtitle', r.invoice_no || ' · NPR ' || r.total,
                                   'at', r.completed_at)
           from public.service_records r join public.services s on s.id = r.service_id
          order by r.completed_at desc limit 5)
        union all
        (select jsonb_build_object('kind', 'audit', 'title', a.action || ' ' || a.entity_type, 'subtitle', coalesce(p.full_name, 'system'),
                                   'at', a.created_at)
           from public.audit_logs a left join public.profiles p on p.id = a.actor_id
          order by a.created_at desc limit 5)) t), '[]')
  ) into result;
  return result;
end;
$$;

-- --------------------------------------------------------- verification -----
create or replace function public.admin_pro_json(p public.professionals)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p.id, 'full_name', pr.full_name, 'phone', pr.phone, 'email', u.email, 'account_status', pr.status,
    'joined', pr.created_at, 'pro_type', p.pro_type, 'verification_status', p.verification_status,
    'verification_note', p.verification_note, 'verified_at', p.verified_at, 'submitted_at', p.updated_at,
    'bio', p.bio, 'experience_years', p.experience_years, 'online', p.online,
    'rating_avg', p.rating_avg, 'rating_count', p.rating_count, 'jobs_completed', p.jobs_completed,
    'acceptance_rate', p.acceptance_rate, 'warranty_policy', p.warranty_policy,
    'base_area', (select name from public.service_areas where id = p.base_area_id),
    'skills', coalesce((select jsonb_agg(c.name order by c.sort_order) from public.professional_skills k
                          join public.categories c on c.id = k.category_id where k.professional_id = p.id), '[]'),
    'skill_ids', coalesce((select jsonb_agg(k.category_id) from public.professional_skills k where k.professional_id = p.id), '[]'),
    'areas', coalesce((select jsonb_agg(a.name order by a.name) from public.professional_areas pa
                         join public.service_areas a on a.id = pa.area_id where pa.professional_id = p.id), '[]'),
    'documents', coalesce((select jsonb_agg(jsonb_build_object('type', d.doc_type, 'path', d.storage_path,
                                                             'uploaded_at', d.uploaded_at, 'reviewed_at', d.reviewed_at))
                             from public.verification_documents d where d.professional_id = p.id), '[]'),
    'badges', coalesce((select jsonb_agg(jsonb_build_object('badge', b.badge, 'checked_at', b.checked_at, 'reference_no', b.reference_no))
                          from public.verification_badges b where b.professional_id = p.id), '[]'),
    'complaints', (select count(*) from public.disputes d join public.bookings bk on bk.id = d.booking_id where bk.pro_id = p.id),
    'claims', (select count(*) from public.warranty_claims w where w.professional_id = p.id),
    'gross_30d', (select coalesce(sum(total), 0) from public.service_records r
                   where r.professional_id = p.id and r.completed_at > now() - interval '30 days'),
    'jobs_today', (select count(*) from public.bookings bk where bk.pro_id = p.id
                    and (bk.scheduled_start at time zone 'Asia/Kathmandu')::date = (now() at time zone 'Asia/Kathmandu')::date),
    'shifts', coalesce((select jsonb_agg(jsonb_build_object('id', s.id, 'weekday', s.weekday, 'start', s.start_time, 'end', s.end_time)
                                         order by s.weekday, s.start_time)
                          from public.staff_shifts s where s.professional_id = p.id), '[]'),
    'on_shift_now', exists (select 1 from public.staff_shifts s where s.professional_id = p.id
                             and s.weekday = extract(dow from now() at time zone 'Asia/Kathmandu')
                             and (now() at time zone 'Asia/Kathmandu')::time between s.start_time and s.end_time)
  )
    from public.profiles pr
    left join auth.users u on u.id = pr.id
   where pr.id = p.id;
$$;

create or replace function public.admin_professionals()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case when public.is_admin()
    then coalesce((select jsonb_agg(public.admin_pro_json(p) order by p.updated_at desc) from public.professionals p), '[]')
    else null end;
$$;

-- Approve / ask for more info / reject, with the badges that were checked.
create or replace function public.admin_decide_verification(
  p_pro uuid, p_decision public.verification_status, p_note text, p_badges text[]
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b text;
begin
  perform public.require_admin();
  if p_decision not in ('approved', 'needs_info', 'rejected') then
    raise exception 'Pick approve, needs info or reject' using errcode = '22023';
  end if;
  if p_decision <> 'approved' and char_length(trim(coalesce(p_note, ''))) < 5 then
    raise exception 'Tell the professional what is missing or why' using errcode = '22023';
  end if;
  update public.professionals
     set verification_status = p_decision,
         verification_note = nullif(trim(p_note), ''),
         verified_at = case when p_decision = 'approved' then now() else verified_at end,
         online = case when p_decision = 'approved' then online else false end
   where id = p_pro;
  if p_decision = 'approved' then
    delete from public.verification_badges where professional_id = p_pro and badge::text <> all (coalesce(p_badges, '{}'));
    foreach b in array coalesce(p_badges, '{}') loop
      insert into public.verification_badges (professional_id, badge, checked_by, checked_at)
      values (p_pro, b::public.badge_type, auth.uid(), now())
      on conflict (professional_id, badge) do update set checked_by = excluded.checked_by, checked_at = now();
    end loop;
  end if;
  update public.verification_documents set reviewed_by = auth.uid(), reviewed_at = now() where professional_id = p_pro;
  perform public.notify(p_pro, 'verification_' || p_decision,
    case p_decision when 'approved' then 'You are verified!'
                    when 'needs_info' then 'Fixit needs more information'
                    else 'Verification not approved' end,
    case p_decision when 'approved' then 'You can now receive jobs. Set your availability to get started.'
                    else trim(p_note) end, '{}');
  perform public.write_audit('verification_' || p_decision, 'professional', p_pro::text,
    jsonb_build_object('note', p_note, 'badges', p_badges));
end;
$$;

-- Suspend / reactivate any account (customers and pros).
create or replace function public.admin_set_account_status(p_user uuid, p_status public.account_status, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  if p_status not in ('active', 'suspended') then
    raise exception 'Only active or suspended' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(p_reason, ''))) < 5 then
    raise exception 'A justification is required for the audit log' using errcode = '22023';
  end if;
  if p_user = auth.uid() then
    raise exception 'You can''t change your own account' using errcode = '22023';
  end if;
  update public.profiles set status = p_status where id = p_user;
  if p_status = 'suspended' then
    perform set_config('app.bypass_protect', 'on', true);
    update public.professionals set online = false where id = p_user;
    perform set_config('app.bypass_protect', 'off', true);
  end if;
  perform public.write_audit('account_' || p_status, 'profile', p_user::text, jsonb_build_object('reason', trim(p_reason)));
end;
$$;

-- Super admin: change someone's role (e.g. make a staff member admin, or
-- move a professional to Fixit Team).
create or replace function public.admin_set_role(p_user uuid, p_role public.user_role)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_super_admin();
  if p_user = auth.uid() then
    raise exception 'You can''t change your own role' using errcode = '22023';
  end if;
  update public.profiles set role = p_role where id = p_user;
  perform public.write_audit('set_role', 'profile', p_user::text, jsonb_build_object('role', p_role));
end;
$$;

create or replace function public.admin_set_pro_type(p_pro uuid, p_type public.pro_type)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  update public.professionals set pro_type = p_type where id = p_pro;
  if p_type = 'fixit_team' and not exists (select 1 from public.staff_shifts where professional_id = p_pro) then
    insert into public.staff_shifts (professional_id, weekday, start_time, end_time, created_by)
    select p_pro, d, '08:00', '18:00', auth.uid() from generate_series(0, 5) d;
  end if;
  perform public.write_audit('set_pro_type', 'professional', p_pro::text, jsonb_build_object('pro_type', p_type));
end;
$$;

-- ------------------------------------------------------------- customers -----
create or replace function public.admin_customers()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return coalesce((select jsonb_agg(x order by x ->> 'last_booking' desc nulls last) from (
    select jsonb_build_object(
      'id', p.id, 'full_name', p.full_name, 'phone', p.phone, 'email', u.email, 'status', p.status,
      'language', p.language, 'joined', p.created_at,
      'area', (select a2.name || ', ' || initcap(a.district::text) from public.addresses a
                 join public.service_areas a2 on a2.id = a.area_id where a.user_id = p.id and a.is_default),
      'address_line', (select a.ward_tole || ' · ' || a.landmark from public.addresses a where a.user_id = p.id and a.is_default),
      'addresses', coalesce((select jsonb_agg(jsonb_build_object('label', a.label, 'line', a.ward_tole || ', ' || coalesce(a2.name, '') || ' (' || a.landmark || ')'))
                               from public.addresses a left join public.service_areas a2 on a2.id = a.area_id where a.user_id = p.id), '[]'),
      'bookings', (select count(*) from public.bookings b where b.customer_id = p.id),
      'completed', (select count(*) from public.bookings b where b.customer_id = p.id and b.status in ('completed', 'closed')),
      'cancelled', (select count(*) from public.bookings b where b.customer_id = p.id and b.status = 'cancelled_by_customer'),
      'spend', (select coalesce(sum(total), 0) from public.service_records r where r.customer_id = p.id)
               + (select coalesce(sum(total), 0) from public.orders o where o.user_id = p.id and o.status <> 'cancelled'),
      'open_complaints', (select count(*) from public.disputes d join public.bookings b on b.id = d.booking_id
                           where b.customer_id = p.id and d.status <> 'resolved')
                         + (select count(*) from public.warranty_claims w where w.customer_id = p.id and w.status in ('submitted', 'escalated')),
      'rating_given', (select round(avg(rating)::numeric, 1) from public.reviews r where r.reviewer_id = p.id and r.direction = 'customer_to_pro'),
      'rating_from_pros', (select round(avg(rating)::numeric, 1) from public.reviews r where r.reviewee_id = p.id and r.direction = 'pro_to_customer'),
      'points', (select coalesce(sum(points), 0) from public.reward_ledger l where l.user_id = p.id),
      'last_booking', (select max(created_at) from public.bookings b where b.customer_id = p.id),
      'last_service', (select s.name from public.bookings b join public.services s on s.id = b.service_id
                        where b.customer_id = p.id order by b.created_at desc limit 1),
      'history', coalesce((select jsonb_agg(jsonb_build_object('ref', b.ref, 'service', s.name, 'status', b.status,
                                                             'at', b.scheduled_start, 'total', r.total) order by b.scheduled_start desc)
                             from public.bookings b join public.services s on s.id = b.service_id
                             left join public.service_records r on r.booking_id = b.id
                            where b.customer_id = p.id), '[]')
    ) x
      from public.profiles p
      left join auth.users u on u.id = p.id
     where p.role = 'customer') t), '[]');
end;
$$;

-- -------------------------------------------------------------- bookings -----
create or replace function public.admin_bookings()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return coalesce((select jsonb_agg(public.booking_json(b) || jsonb_build_object(
      'customer_name', (select full_name from public.profiles where id = b.customer_id),
      'customer_id', b.customer_id,
      'sla_minutes', case when b.urgent then (public.setting('dispatch_sla_urgent_min'))::text::int
                          else (public.setting('dispatch_sla_scheduled_min'))::text::int end,
      'waiting_minutes', case when b.status = 'awaiting_dispatch'
                              then round(extract(epoch from now() - coalesce(
                                     (select max(e.created_at) from public.booking_status_events e
                                       where e.booking_id = b.id and e.to_status = 'awaiting_dispatch'), b.created_at)) / 60) end,
      'suggested_team', case when b.status = 'awaiting_dispatch'
                             then (select public.pro_card(public.suggest_fixit_team_member(b.service_id, b.area_id, b.scheduled_start, b.scheduled_end))) end,
      'open_dispute', exists (select 1 from public.disputes d where d.booking_id = b.id and d.status <> 'resolved')
    ) order by b.created_at desc)
    from (select * from public.bookings order by created_at desc limit 500) b), '[]');
end;
$$;

create or replace function public.admin_booking_detail(p_booking uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return (select public.booking_json(b) || jsonb_build_object(
    'customer_name', (select full_name from public.profiles where id = b.customer_id),
    'customer_phone', (select phone from public.profiles where id = b.customer_id),
    'address', (select to_jsonb(x) - 'booking_id' from public.booking_addresses x where x.booking_id = b.id),
    'events', coalesce((select jsonb_agg(jsonb_build_object('to_status', e.to_status, 'from_status', e.from_status, 'note', e.note,
                                                          'created_at', e.created_at,
                                                          'actor', (select full_name from public.profiles where id = e.actor_id))
                                         order by e.created_at)
                          from public.booking_status_events e where e.booking_id = b.id), '[]'),
    'offers', coalesce((select jsonb_agg(jsonb_build_object('pro', pr.full_name, 'status', o.status, 'rank', o.rank,
                                                          'offered_at', o.offered_at, 'reason', o.reject_reason) order by o.rank)
                          from public.booking_request_offers o join public.profiles pr on pr.id = o.professional_id
                         where o.booking_id = b.id), '[]'),
    'dispatch', coalesce((select jsonb_agg(jsonb_build_object('pro', pr.full_name, 'auto', d.auto, 'reason', d.reason,
                                                            'assigned_at', d.assigned_at,
                                                            'by', (select full_name from public.profiles where id = d.assigned_by)))
                            from public.dispatch_assignments d join public.profiles pr on pr.id = d.professional_id
                           where d.booking_id = b.id), '[]'),
    'notes', coalesce((select jsonb_agg(jsonb_build_object('note', a.details ->> 'note', 'at', a.created_at,
                                                         'by', (select full_name from public.profiles where id = a.actor_id))
                                        order by a.created_at)
                         from public.audit_logs a where a.entity_type = 'booking' and a.entity_id = b.id::text
                          and a.action = 'booking_note'), '[]'),
    'payments', coalesce((select jsonb_agg(jsonb_build_object('amount', pm.amount, 'status', pm.status, 'method', pm.method,
                                                            'at', pm.created_at))
                            from public.payments pm where pm.booking_id = b.id), '[]')
  ) from public.bookings b where b.id = p_booking);
end;
$$;

create or replace function public.admin_booking_note(p_booking uuid, p_note text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  if char_length(trim(coalesce(p_note, ''))) < 2 then
    raise exception 'Write a note' using errcode = '22023';
  end if;
  perform public.write_audit('booking_note', 'booking', p_booking::text, jsonb_build_object('note', trim(p_note)));
end;
$$;

-- Cancel on the customer's behalf, optionally refunding what was paid (mock).
create or replace function public.admin_cancel_booking(p_booking uuid, p_reason text, p_refund boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
begin
  perform public.require_admin();
  select * into b from public.bookings where id = p_booking for update;
  if not public.booking_transition_allowed(b.status, 'cancelled_by_customer') then
    raise exception 'This booking can no longer be cancelled (status %)', b.status using errcode = '22023';
  end if;
  update public.booking_request_offers set status = 'withdrawn' where booking_id = p_booking and status = 'pending';
  update public.bookings set status = 'cancelled_by_customer', cancel_reason = 'Cancelled by Fixit: ' || trim(p_reason),
                             cancellation_fee = 0
   where id = p_booking;
  if p_refund then
    update public.payments set status = 'refunded' where booking_id = p_booking and status in ('succeeded', 'pending');
  end if;
  if b.voucher_id is not null then
    update public.user_vouchers set used_at = null where id = b.voucher_id;
  end if;
  perform public.notify(b.customer_id, 'booking_cancelled', 'Booking cancelled by Fixit',
    b.ref || ': ' || trim(p_reason), jsonb_build_object('booking_id', p_booking));
  if b.pro_id is not null then
    perform public.notify(b.pro_id, 'booking_cancelled', 'Booking cancelled by Fixit', b.ref || ': ' || trim(p_reason),
      jsonb_build_object('booking_id', p_booking));
  end if;
  perform public.write_audit('cancel_booking', 'booking', p_booking::text,
    jsonb_build_object('reason', p_reason, 'refund', p_refund));
end;
$$;

-- Dispatch desk: assign (or reassign) a professional to a booking.
create or replace function public.assign_dispatch(p_booking uuid, p_pro uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.bookings;
begin
  perform public.require_admin();
  select * into b from public.bookings where id = p_booking for update;
  if not exists (select 1 from public.professionals where id = p_pro and verification_status = 'approved') then
    raise exception 'Pick an approved professional' using errcode = '22023';
  end if;
  if not public.pro_is_free(p_pro, b.scheduled_start, b.scheduled_end, b.id) then
    raise exception 'That professional is not free at this time' using errcode = '22023';
  end if;
  if b.status = 'awaiting_dispatch' then
    perform public.do_assign_team(p_booking, p_pro, false, auth.uid());
  elsif b.status in ('requested', 'rejected', 'expired') then
    update public.booking_request_offers set status = 'withdrawn' where booking_id = p_booking and status = 'pending';
    insert into public.dispatch_assignments (booking_id, professional_id, assigned_by, auto, reason)
    values (p_booking, p_pro, auth.uid(), false, coalesce(b.fallback_reason, 'no_availability'));
    update public.bookings set pro_id = p_pro, status = 'accepted' where id = p_booking;
  elsif b.status = 'accepted' then
    insert into public.dispatch_assignments (booking_id, professional_id, assigned_by, auto, reason)
    values (p_booking, p_pro, auth.uid(), false, coalesce(b.fallback_reason, 'pro_cancelled'));
    update public.bookings set pro_id = p_pro where id = p_booking;
    perform public.notify(p_pro, 'job_assigned', 'New job assigned', 'Booking ' || b.ref || ' has been assigned to you.',
      jsonb_build_object('booking_id', p_booking));
  else
    raise exception 'Can''t reassign a booking that is %', b.status using errcode = '22023';
  end if;
  perform public.write_audit('assign_dispatch', 'booking', p_booking::text, jsonb_build_object('pro', p_pro));
end;
$$;

-- Approved pros (independent or Fixit Team) free for this booking's slot.
create or replace function public.admin_candidates(p_booking uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  b public.bookings;
begin
  perform public.require_admin();
  select * into b from public.bookings where id = p_booking;
  return coalesce((select jsonb_agg(public.pro_card(p.id) || jsonb_build_object(
             'free', public.pro_is_free(p.id, b.scheduled_start, b.scheduled_end, b.id),
             'suggested', p.id = public.suggest_fixit_team_member(b.service_id, b.area_id, b.scheduled_start, b.scheduled_end))
           order by (p.pro_type = 'fixit_team') desc, p.rating_avg desc)
      from public.professionals p
      join public.services s on s.id = b.service_id
     where p.verification_status = 'approved'
       and exists (select 1 from public.professional_skills k where k.professional_id = p.id and k.category_id = s.category_id)), '[]');
end;
$$;

-- ------------------------------------------------------ claims & disputes ----
create or replace function public.admin_claims()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return jsonb_build_object(
    'claims', coalesce((select jsonb_agg(jsonb_build_object(
        'id', w.id, 'kind', 'claim', 'status', w.status, 'description', w.description, 'photo_paths', w.photo_paths,
        'preferred_start', w.preferred_start, 'respond_by', w.respond_by, 'reject_reason', w.reject_reason,
        'created_at', w.created_at, 'escalated_at', w.escalated_at, 'resolved_at', w.resolved_at,
        'record_id', r.id, 'booking_id', r.booking_id, 'invoice_no', r.invoice_no, 'total', r.total,
        'scope_text', r.scope_text, 'warranty_expires_at', r.warranty_expires_at,
        'service', s.name, 'customer', cu.full_name, 'pro', pr.full_name, 'pro_id', w.professional_id)
        order by (w.status in ('escalated', 'submitted')) desc, w.created_at desc)
        from public.warranty_claims w
        join public.service_records r on r.id = w.record_id
        join public.services s on s.id = r.service_id
        join public.profiles cu on cu.id = w.customer_id
        join public.profiles pr on pr.id = w.professional_id), '[]'),
    'disputes', coalesce((select jsonb_agg(jsonb_build_object(
        'id', d.id, 'kind', 'dispute', 'status', d.status, 'customer_statement', d.customer_statement,
        'pro_statement', d.pro_statement, 'decision', d.decision, 'refund_amount', d.refund_amount,
        'admin_note', d.admin_note, 'sla_due_at', d.sla_due_at, 'created_at', d.created_at, 'resolved_at', d.resolved_at,
        'booking_id', b.id, 'booking_ref', b.ref, 'booking_status', b.status, 'service', s.name,
        'customer', cu.full_name, 'pro', pr.full_name,
        'total', (select total from public.service_records where booking_id = b.id),
        'messages', coalesce((select jsonb_agg(jsonb_build_object('from', sp.full_name, 'body', m.body,
                                                                'photo', m.photo_path is not null, 'at', m.created_at)
                                               order by m.created_at)
                                from public.conversations c join public.messages m on m.conversation_id = c.id
                                join public.profiles sp on sp.id = m.sender_id
                               where c.booking_id = b.id), '[]'))
        order by (d.status <> 'resolved') desc, d.sla_due_at)
        from public.disputes d
        join public.bookings b on b.id = d.booking_id
        join public.services s on s.id = b.service_id
        join public.profiles cu on cu.id = b.customer_id
        left join public.profiles pr on pr.id = b.pro_id), '[]'));
end;
$$;

-- Decide an escalated (or any open) warranty claim.
create or replace function public.admin_resolve_claim(
  p_claim uuid, p_decision public.dispute_decision, p_refund int, p_note text, p_revisit timestamptz default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.warranty_claims;
  r public.service_records;
  b public.bookings;
  pro uuid;
  new_id uuid;
begin
  perform public.require_admin();
  select * into c from public.warranty_claims where id = p_claim for update;
  if c.status in ('resolved', 'rejected') then
    raise exception 'This claim is already closed' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(p_note, ''))) < 5 then
    raise exception 'Add a note for the record' using errcode = '22023';
  end if;
  select * into r from public.service_records where id = c.record_id;
  select * into b from public.bookings where id = r.booking_id;

  if p_decision = 'revisit' then
    if p_revisit is null or p_revisit < now() then
      raise exception 'Pick a revisit time' using errcode = '22023';
    end if;
    -- The original pro if they can still work, otherwise Fixit Team.
    pro := case when exists (select 1 from public.professionals where id = c.professional_id and verification_status = 'approved')
                     and public.pro_is_free(c.professional_id, p_revisit, p_revisit + interval '2 hours')
                then c.professional_id
                else public.suggest_fixit_team_member(b.service_id, b.area_id, p_revisit, p_revisit + interval '2 hours') end;
    if pro is null then
      raise exception 'Nobody is free at that time; pick another' using errcode = '22023';
    end if;
    insert into public.bookings (customer_id, pro_id, service_id, status, fulfilment_type, fallback_reason,
                                 scheduled_start, scheduled_end, problem_text, estimated_min, estimated_max,
                                 payment_method, area_id, landmark, warranty_claim_id)
    values (b.customer_id, pro, b.service_id, 'accepted',
            case when pro = c.professional_id then b.fulfilment_type else 'fixit_team' end,
            case when pro = c.professional_id then b.fallback_reason else 'warranty_revisit' end,
            p_revisit, p_revisit + interval '2 hours', 'Warranty revisit: ' || c.description, 0, 0,
            b.payment_method, b.area_id, b.landmark, c.id)
    returning id into new_id;
    insert into public.booking_addresses (booking_id, district, ward_tole, landmark, lat, lng)
    select new_id, district, ward_tole, landmark, lat, lng from public.booking_addresses where booking_id = b.id;
    insert into public.conversations (booking_id, customer_id, pro_id) values (new_id, b.customer_id, pro);
    update public.warranty_claims set status = 'revisit_scheduled', revisit_booking_id = new_id where id = p_claim;
    perform public.notify(pro, 'job_assigned', 'Warranty revisit assigned', 'Fixit assigned a warranty revisit to you.',
      jsonb_build_object('booking_id', new_id));
  elsif p_decision in ('partial_refund', 'full_refund') then
    insert into public.payments (booking_id, payer_id, method, amount, status, provider)
    values (b.id, b.customer_id, b.payment_method,
            case when p_decision = 'full_refund' then r.total else least(coalesce(p_refund, 0), r.total) end,
            'refunded', 'mock');
    update public.warranty_claims set status = 'resolved', resolved_at = now() where id = p_claim;
  else
    update public.warranty_claims set status = 'rejected', reject_reason = trim(p_note), resolved_at = now() where id = p_claim;
  end if;
  perform public.notify(c.customer_id, 'warranty_claim_update', 'Update on your warranty claim',
    case p_decision when 'revisit' then 'A free revisit is booked.'
                    when 'full_refund' then 'Fixit refunded the job in full.'
                    when 'partial_refund' then 'Fixit issued a partial refund.'
                    else 'Fixit reviewed your claim: ' || trim(p_note) end,
    jsonb_build_object('record_id', r.id));
  perform public.write_audit('resolve_claim', 'warranty_claim', p_claim::text,
    jsonb_build_object('decision', p_decision, 'refund', p_refund, 'note', p_note));
end;
$$;

create or replace function public.admin_resolve_dispute(
  p_dispute uuid, p_decision public.dispute_decision, p_refund int, p_note text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  d public.disputes;
  b public.bookings;
  amount int;
begin
  perform public.require_admin();
  select * into d from public.disputes where id = p_dispute for update;
  if d.status = 'resolved' then
    raise exception 'Already resolved' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(p_note, ''))) < 5 then
    raise exception 'Add a note for the record' using errcode = '22023';
  end if;
  select * into b from public.bookings where id = d.booking_id for update;
  amount := case p_decision
              when 'full_refund' then coalesce((select total from public.service_records where booking_id = b.id), b.estimated_min)
              when 'partial_refund' then greatest(coalesce(p_refund, 0), 0)
              else null end;
  if amount is not null then
    insert into public.payments (booking_id, payer_id, method, amount, status, provider)
    values (b.id, b.customer_id, b.payment_method, amount, 'refunded', 'mock');
  end if;
  update public.disputes
     set status = 'resolved', decision = p_decision, refund_amount = amount, admin_note = trim(p_note),
         resolved_by = auth.uid(), resolved_at = now()
   where id = p_dispute;
  if b.status = 'disputed' then
    update public.bookings set status = case when exists (select 1 from public.service_records where booking_id = b.id)
                                             then 'completed'::public.booking_status else 'closed'::public.booking_status end
     where id = b.id;
  end if;
  perform public.notify(b.customer_id, 'dispute_resolved', 'Your report was resolved', trim(p_note),
    jsonb_build_object('booking_id', b.id));
  if b.pro_id is not null then
    perform public.notify(b.pro_id, 'dispute_resolved', 'A report on ' || b.ref || ' was resolved', trim(p_note),
      jsonb_build_object('booking_id', b.id));
  end if;
  perform public.write_audit('resolve_dispute', 'dispute', p_dispute::text,
    jsonb_build_object('decision', p_decision, 'refund', amount, 'note', p_note));
end;
$$;

-- --------------------------------------------------------------- payouts -----
-- What each independent pro is owed since their last payout period.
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
                                  'since', last.period_end, 'jobs', count(r.id), 'gross', coalesce(sum(r.total), 0),
                                  'commission', coalesce(sum(round(r.total * public.commission_percent() / 100)), 0),
                                  'net', coalesce(sum(r.total - round(r.total * public.commission_percent() / 100)), 0)) x
          from public.professionals p
          join public.profiles pr on pr.id = p.id
          left join lateral (select max(period_end) period_end from public.payouts po where po.professional_id = p.id) last on true
          join public.service_records r on r.professional_id = p.id and not r.warranty_by_fixit
               and (last.period_end is null or (r.completed_at at time zone 'Asia/Kathmandu')::date > last.period_end)
         where p.pro_type = 'independent'
         group by p.id, pr.full_name, last.period_end) t), '[]'),
    'history', coalesce((select jsonb_agg(to_jsonb(po) || jsonb_build_object('name', pr.full_name,
                                            'paid_by_name', (select full_name from public.profiles where id = po.paid_by))
                                          order by po.created_at desc)
                           from public.payouts po join public.profiles pr on pr.id = po.professional_id), '[]'));
end;
$$;

-- "Mark as paid" (mock): records the payout for everything owed until today.
create or replace function public.admin_mark_paid(p_pro uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  last date;
  g int;
  c int;
  first_day date;
  po public.payouts;
begin
  perform public.require_admin();
  select max(period_end) into last from public.payouts where professional_id = p_pro;
  select coalesce(sum(total), 0), coalesce(sum(round(total * public.commission_percent() / 100)), 0),
         min((completed_at at time zone 'Asia/Kathmandu')::date)
    into g, c, first_day
    from public.service_records
   where professional_id = p_pro and not warranty_by_fixit
     and (last is null or (completed_at at time zone 'Asia/Kathmandu')::date > last);
  if g = 0 then
    raise exception 'Nothing is owed to this professional' using errcode = '22023';
  end if;
  insert into public.payouts (professional_id, period_start, period_end, gross, commission, net, paid_at, paid_by)
  values (p_pro, first_day, (now() at time zone 'Asia/Kathmandu')::date, g, c, g - c, now(), auth.uid())
  returning * into po;
  perform public.notify(p_pro, 'payout_paid', 'Payout sent', 'NPR ' || (g - c) || ' has been paid to you.', '{}');
  perform public.write_audit('mark_paid', 'payout', po.id::text, jsonb_build_object('pro', p_pro, 'net', g - c));
  return to_jsonb(po);
end;
$$;

-- ------------------------------------------------------------ broadcasts -----
create or replace function public.admin_broadcast(p_audience text, p_title text, p_body text)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  n int;
begin
  perform public.require_admin();
  if p_audience not in ('customers', 'pros', 'everyone') then
    raise exception 'Pick an audience' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(p_title, ''))) < 3 or char_length(trim(coalesce(p_body, ''))) < 3 then
    raise exception 'Write a title and a message' using errcode = '22023';
  end if;
  insert into public.notifications (user_id, kind, title, body)
  select id, 'announcement', trim(p_title), trim(p_body) from public.profiles
   where status = 'active'
     and (p_audience = 'everyone'
          or p_audience = 'customers' and role = 'customer'
          or p_audience = 'pros' and role = 'professional');
  get diagnostics n = row_count;
  perform public.write_audit('broadcast', 'notification', null,
    jsonb_build_object('audience', p_audience, 'title', p_title, 'recipients', n));
  return n;
end;
$$;

-- ------------------------------------------------------- audit + staff -------
create or replace function public.admin_audit(p_limit int default 300)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'action', a.action, 'entity_type', a.entity_type,
                                                     'entity_id', a.entity_id, 'details', a.details, 'at', a.created_at,
                                                     'actor', coalesce(p.full_name, 'system')) order by a.created_at desc)
                     from (select * from public.audit_logs order by created_at desc limit p_limit) a
                     left join public.profiles p on p.id = a.actor_id), '[]');
end;
$$;

create or replace function public.admin_staff()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'full_name', p.full_name, 'email', u.email,
                                                     'role', p.role, 'status', p.status) order by p.role desc, p.full_name)
                     from public.profiles p left join auth.users u on u.id = p.id
                    where p.role in ('admin', 'super_admin')), '[]');
end;
$$;

-- Find any account by email (super admin promoting a new staff member).
create or replace function public.admin_find_user(p_email text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_super_admin();
  return (select jsonb_build_object('id', p.id, 'full_name', p.full_name, 'email', u.email, 'role', p.role, 'status', p.status)
            from auth.users u join public.profiles p on p.id = u.id
           where lower(u.email) = lower(trim(p_email)));
end;
$$;

-- The dispatch desk's auto-dispatch switch is an operational toggle any
-- admin may use (other settings are super-admin only).
create or replace function public.admin_set_auto_dispatch(p_on boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  update public.app_settings set value = to_jsonb(p_on), updated_by = auth.uid() where key = 'auto_dispatch';
  perform public.write_audit('set_auto_dispatch', 'app_settings', 'auto_dispatch', jsonb_build_object('on', p_on));
end;
$$;

-- ------------------------------------------------------------ user study -----
create or replace function public.admin_study()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return coalesce((select jsonb_agg(jsonb_build_object(
      'id', s.id, 'participant', s.participant_code, 'device', s.device, 'app_version', s.app_version,
      'started_at', s.started_at, 'ended_at', s.ended_at,
      'sus', (select score from public.study_sus_responses r where r.session_id = s.id),
      'sus_answers', (select answers from public.study_sus_responses r where r.session_id = s.id),
      'feedback', (select to_jsonb(f) - 'session_id' from public.study_feedback f where f.session_id = s.id),
      'tasks', coalesce((select jsonb_agg(jsonb_build_object('task', t.task_key, 'outcome', t.outcome,
                                                           'seconds', extract(epoch from (t.ended_at - t.started_at))::int,
                                                           'errors', t.error_count, 'taps', t.tap_count) order by t.task_key)
                           from public.study_task_results t where t.session_id = s.id), '[]'))
    order by s.participant_code)
    from public.study_sessions s), '[]');
end;
$$;

-- --------------------------------------------------------------- grants ------
do $$
declare f text;
begin
  foreach f in array array[
    'require_admin', 'require_super_admin', 'admin_dashboard', 'admin_pro_json', 'admin_professionals',
    'admin_decide_verification', 'admin_set_account_status', 'admin_set_role', 'admin_set_pro_type',
    'admin_customers', 'admin_bookings', 'admin_booking_detail', 'admin_booking_note', 'admin_cancel_booking',
    'assign_dispatch', 'admin_candidates', 'admin_claims', 'admin_resolve_claim', 'admin_resolve_dispute',
    'admin_payouts', 'admin_mark_paid', 'admin_broadcast', 'admin_audit', 'admin_staff', 'admin_find_user',
    'admin_study', 'admin_set_auto_dispatch'
  ] loop
    execute format('revoke execute on function public.%I from anon', f);
  end loop;
end $$;
revoke execute on function public.admin_pro_json from authenticated;
