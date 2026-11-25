-- Maps: rank pros from the customer's exact pin, and return each pro's base
-- area centre so the app can show them on a map. Only the area centre is
-- returned (never a pro's home or live position).

drop function if exists public.available_pros(int, int, timestamptz, timestamptz);

create or replace function public.available_pros(
  p_service int, p_area int, p_start timestamptz, p_end timestamptz,
  p_lat double precision default null, p_lng double precision default null
)
returns table (
  id uuid, full_name text, avatar_url text, rating_avg numeric, rating_count int,
  jobs_completed int, experience_years int, acceptance_rate numeric,
  distance_km numeric, badges text[], base_lat double precision, base_lng double precision
)
language sql
stable
security definer
set search_path = ''
as $$
  select p.id, pr.full_name, pr.avatar_url, p.rating_avg, p.rating_count, p.jobs_completed,
         p.experience_years, p.acceptance_rate,
         public.distance_km(ba.lat, ba.lng, coalesce(p_lat, a.lat), coalesce(p_lng, a.lng)),
         coalesce((select array_agg(vb.badge::text order by vb.badge)
                     from public.verification_badges vb where vb.professional_id = p.id), '{}'),
         ba.lat, ba.lng
    from public.professionals p
    join public.profiles pr on pr.id = p.id and pr.status = 'active'
    join public.services s on s.id = p_service
    join public.service_areas a on a.id = p_area
    left join public.service_areas ba on ba.id = p.base_area_id
   where p.pro_type = 'independent'
     and p.verification_status = 'approved'
     and exists (select 1 from public.professional_skills k
                 where k.professional_id = p.id and k.category_id = s.category_id)
     and exists (select 1 from public.professional_areas pa
                 where pa.professional_id = p.id and pa.area_id = p_area)
     and public.pro_is_free(p.id, p_start, p_end)
   order by 9 nulls last, p.rating_avg desc, p.acceptance_rate desc;
$$;

revoke execute on function public.available_pros(int, int, timestamptz, timestamptz, double precision, double precision)
  from public, anon;
grant execute on function public.available_pros(int, int, timestamptz, timestamptz, double precision, double precision)
  to authenticated;
