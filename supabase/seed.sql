-- =============================================================================
-- Fixit demo seed (P1: settings, areas, catalogue, people, availability,
-- badges). Bookings/records/claims/reviews are added in P3, store in P5.
--
-- Runs automatically on `supabase db reset`. TEST DATA ONLY: names, phone
-- numbers and addresses are invented.
--
-- Demo logins (all use password FixitDemo2026!):
--   customer     demo.customer@fixit.test
--   professional demo.pro@fixit.test
--   fixit team   demo.team@fixit.test
--   admin        demo.admin@fixit.test
--   super admin  demo.super@fixit.test
-- =============================================================================

-- ------------------------------------------------------------- settings ------
insert into public.app_settings (key, value, description) values
  ('commission_percent',         '15',    'Fixit commission on marketplace jobs (%)'),
  ('cancellation_fee',           '200',   'Fee (NPR) when a customer cancels after acceptance'),
  ('request_expiry_minutes',     '15',    'Minutes a pro has to answer an offer'),
  ('auto_dispatch',              'false', 'Assign Fixit Team suggestions automatically'),
  ('dispatch_sla_urgent_min',    '15',    'Target minutes to assign Fixit Team (urgent)'),
  ('dispatch_sla_scheduled_min', '120',   'Target minutes to assign Fixit Team (scheduled)'),
  ('no_show_minutes',            '30',    'Minutes after start with no "on the way" before fallback'),
  ('claim_response_hours',       '24',    'Hours a pro has to answer a warranty claim'),
  ('travel_buffer_minutes',      '30',    'Default gap between a pro''s jobs')
on conflict (key) do update set value = excluded.value;

insert into public.reward_rules (key, points, per_amount, description) values
  ('booking_completed', 1,   100,  '1 point per NPR 100 spent'),
  ('verified_review',   20,  null, 'Leave a verified review'),
  ('referral',          100, null, 'A friend completes their first booking'),
  ('tier_silver',       500, null, 'Points needed for Silver'),
  ('tier_gold',         1500, null, 'Points needed for Gold')
on conflict (key) do update set points = excluded.points;

-- ---------------------------------------------------------- service areas ----
insert into public.service_areas (district, name, name_ne, lat, lng) values
  ('kathmandu', 'Baneshwor',      'बानेश्वर',      27.6915, 85.3420),
  ('kathmandu', 'Koteshwor',      'कोटेश्वर',      27.6789, 85.3494),
  ('kathmandu', 'Thamel',         'ठमेल',          27.7154, 85.3123),
  ('kathmandu', 'Maharajgunj',    'महाराजगञ्ज',    27.7396, 85.3300),
  ('kathmandu', 'Kalanki',        'कलंकी',         27.6933, 85.2817),
  ('kathmandu', 'Chabahil',       'चाबहिल',        27.7176, 85.3466),
  ('kathmandu', 'Budhanilkantha', 'बूढानीलकण्ठ',   27.7654, 85.3650),
  ('kathmandu', 'Kirtipur',       'कीर्तिपुर',      27.6787, 85.2775),
  ('lalitpur',  'Patan',          'पाटन',          27.6727, 85.3253),
  ('lalitpur',  'Jawalakhel',     'जावलाखेल',      27.6727, 85.3136),
  ('lalitpur',  'Pulchowk',       'पुल्चोक',        27.6780, 85.3188),
  ('lalitpur',  'Sanepa',         'सानेपा',         27.6851, 85.3055),
  ('lalitpur',  'Satdobato',      'सातदोबाटो',     27.6585, 85.3247),
  ('lalitpur',  'Imadol',         'इमाडोल',        27.6620, 85.3420),
  ('bhaktapur', 'Suryabinayak',   'सूर्यविनायक',    27.6600, 85.4280),
  ('bhaktapur', 'Madhyapur Thimi','मध्यपुर थिमी',   27.6800, 85.3870),
  ('bhaktapur', 'Kamalbinayak',   'कमलविनायक',     27.6760, 85.4370),
  ('bhaktapur', 'Durbar Square',  'दरबार स्क्वायर', 27.6722, 85.4280),
  ('bhaktapur', 'Sallaghari',     'सल्लाघारी',      27.6740, 85.4150)
on conflict (district, name) do nothing;

-- -------------------------------------------------------------- catalogue ----
insert into public.categories (slug, name, name_ne, icon, sort_order) values
  ('plumbing',         'Plumbing',         'प्लम्बिङ',           'plumbing',            1),
  ('electrical',       'Electrical',       'बिजुली',             'electrical_services', 2),
  ('cleaning',         'Cleaning',         'सफाइ',               'cleaning_services',   3),
  ('carpentry',        'Carpentry',        'सिकर्मी',            'carpenter',           4),
  ('appliance_repair', 'Appliance repair', 'उपकरण मर्मत',        'kitchen',             5),
  ('moving',           'Moving',           'सामान सार्ने',        'local_shipping',      6)
on conflict (slug) do nothing;

-- (category slug, name, name_ne, min, max, warranty days, chips, sort)
insert into public.services (category_id, name, name_ne, price_min, price_max, default_warranty_days, quick_chips, sort_order)
select c.id, s.name, s.name_ne, s.min, s.max, s.warranty, s.chips, s.sort
from (values
  ('plumbing', 'Leaking tap',            'धारा चुहिने',          500,  1200, 30, array['leaking','dripping','loose handle'], 1),
  ('plumbing', 'Blocked drain',          'ढल थुनिएको',           800,  2000, 15, array['blocked','slow drain','bad smell'], 2),
  ('plumbing', 'Pipe burst',             'पाइप फुटेको',          1500, 5000, 60, array['burst','no water','flooding'], 3),
  ('plumbing', 'Water tank cleaning',    'पानी ट्याङ्की सफाइ',   1500, 3500, 7,  array['dirty water','algae','smell'], 4),
  ('plumbing', 'Motor / pump repair',    'मोटर / पम्प मर्मत',    1200, 4000, 30, array['not starting','noise','no pressure'], 5),
  ('plumbing', 'Other plumbing',         'अन्य प्लम्बिङ',         500,  3000, 30, array[]::text[], 6),
  ('electrical', 'Switch / socket repair','स्विच / सकेट मर्मत',   400,  1000, 30, array['sparking','loose','not working'], 1),
  ('electrical', 'Wiring fault',          'वायरिङ समस्या',        1000, 4000, 60, array['tripping','burning smell','no power'], 2),
  ('electrical', 'Fan / light install',   'पंखा / बत्ती जडान',    500,  1500, 30, array['new install','noise','flickering'], 3),
  ('electrical', 'Inverter / battery',    'इन्भर्टर / ब्याट्री',   1000, 3500, 30, array['not charging','beeping','short backup'], 4),
  ('electrical', 'Other electrical',      'अन्य बिजुली',          500,  3000, 30, array[]::text[], 5),
  ('cleaning', 'Home deep cleaning',     'घर गहिरो सफाइ',        4000, 9000, 3,  array['2BHK','3BHK','after renovation'], 1),
  ('cleaning', 'Bathroom cleaning',      'बाथरुम सफाइ',          1200, 2500, 3,  array['stains','mould','smell'], 2),
  ('cleaning', 'Kitchen cleaning',       'भान्सा सफाइ',          1500, 3500, 3,  array['grease','chimney','cabinets'], 3),
  ('cleaning', 'Sofa / carpet cleaning', 'सोफा / कार्पेट सफाइ',  1500, 4000, 3,  array['stains','dust','pet hair'], 4),
  ('carpentry', 'Door / window repair',  'ढोका / झ्याल मर्मत',   800,  2500, 30, array['stuck','broken hinge','lock'], 1),
  ('carpentry', 'Furniture assembly',    'फर्निचर जोड्ने',       800,  3000, 15, array['bed','wardrobe','table'], 2),
  ('carpentry', 'Furniture repair',      'फर्निचर मर्मत',        1000, 4000, 30, array['loose joint','broken leg','drawer'], 3),
  ('carpentry', 'Custom shelves',        'सेल्फ बनाउने',          2500, 8000, 60, array['wall shelf','kitchen rack'], 4),
  ('appliance_repair', 'Washing machine repair', 'वासिङ मेसिन मर्मत', 1200, 4500, 30, array['not spinning','leaking','noise'], 1),
  ('appliance_repair', 'Refrigerator repair',    'फ्रिज मर्मत',        1500, 6000, 30, array['not cooling','noise','ice build-up'], 2),
  ('appliance_repair', 'TV repair',              'टिभी मर्मत',         1000, 5000, 30, array['no picture','no sound','lines'], 3),
  ('appliance_repair', 'Water purifier service', 'पानी फिल्टर सर्भिस',  800,  2500, 15, array['filter change','slow flow','taste'], 4),
  ('appliance_repair', 'Geyser repair',          'गिजर मर्मत',          1000, 3500, 30, array['no hot water','leaking','tripping'], 5),
  ('moving', 'Room shifting',            'कोठा सार्ने',           3000, 8000, 0,  array['1 room','2 rooms','same area'], 1),
  ('moving', 'House shifting',           'घर सार्ने',             8000, 25000, 0, array['2BHK','3BHK','different city'], 2),
  ('moving', 'Office shifting',          'अफिस सार्ने',           10000, 40000, 0, array['desks','computers','files'], 3),
  ('moving', 'Single item move',         'एउटा सामान सार्ने',     1000, 3000, 0,  array['fridge','sofa','bed'], 4)
) as s(slug, name, name_ne, min, max, warranty, chips, sort)
join public.categories c on c.slug = s.slug
on conflict (category_id, name) do nothing;

-- ------------------------------------------------------------ demo users -----
-- Helper used only by this seed: creates an auth user (+ email identity) the
-- way Supabase Auth would. handle_new_user() then creates the profile row.
create or replace function pg_temp.demo_user(
  p_email text, p_name text, p_role text, p_phone text, p_language text default 'en'
)
returns uuid
language plpgsql
as $$
declare
  uid uuid := md5(p_email)::uuid;   -- deterministic, so re-seeding gives the same ids
begin
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change,
    email_change_token_current, phone_change, phone_change_token, reauthentication_token
  ) values (
    '00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', p_email,
    extensions.crypt('FixitDemo2026!', extensions.gen_salt('bf')), now(),
    '{"provider": "email", "providers": ["email"]}',
    jsonb_build_object('full_name', p_name, 'role', p_role),
    now() - interval '120 days', now(),
    '', '', '', '', '', '', '', ''
  ) on conflict (id) do nothing;

  insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
  values (uid, uid, uid::text, jsonb_build_object('sub', uid::text, 'email', p_email, 'email_verified', true),
          'email', now(), now(), now())
  on conflict do nothing;

  -- Profile row exists via trigger; fill in the rest (and staff roles, which
  -- can never come from sign-up metadata).
  update public.profiles
     set role = p_role::public.user_role, full_name = p_name, phone = p_phone,
         language = p_language, onboarded_at = now() - interval '120 days'
   where id = uid;
  return uid;
end;
$$;

-- Creates an approved/pending professional with skills, areas, badges and
-- availability. p_type: 'independent' or 'fixit_team'.
create or replace function pg_temp.demo_pro(
  p_email text, p_name text, p_phone text, p_type text, p_status text,
  p_categories text[], p_district text, p_areas text[], p_years int,
  p_rating numeric, p_jobs int, p_bio text, p_badges text[],
  p_days int[] default array[0, 1, 2, 3, 4, 5],   -- Sun..Fri (Saturday is the weekend)
  p_start time default '09:00', p_end time default '18:00'
)
returns uuid
language plpgsql
as $$
declare
  uid uuid := pg_temp.demo_user(p_email, p_name, 'professional', p_phone);
  d int;
  b text;
  base int;
begin
  select id into base from public.service_areas
   where district = p_district::public.district and name = p_areas[1];

  insert into public.professionals (id, pro_type, bio, experience_years, verification_status,
                                    verified_at, rating_avg, rating_count, jobs_completed,
                                    acceptance_rate, online, base_area_id, warranty_policy)
  values (uid, p_type::public.pro_type, p_bio, p_years, p_status::public.verification_status,
          case when p_status = 'approved' then now() - interval '90 days' end,
          p_rating, case when p_jobs > 0 then greatest(p_jobs / 2, 1) else 0 end, p_jobs,
          case when p_type = 'fixit_team' then 100 else 85 + (p_years % 15) end,
          p_status = 'approved', base,
          case when p_type = 'fixit_team'
               then 'Warranty provided by Fixit on every job.'
               else 'Free revisit for any fault in my work during the warranty period.' end)
  on conflict (id) do nothing;

  insert into public.professional_skills (professional_id, category_id)
  select uid, c.id from public.categories c where c.slug = any (p_categories)
  on conflict do nothing;

  insert into public.professional_areas (professional_id, area_id)
  select uid, a.id from public.service_areas a
   where a.district = p_district::public.district and a.name = any (p_areas)
  on conflict do nothing;

  foreach b in array p_badges loop
    insert into public.verification_badges (professional_id, badge, checked_at, reference_no)
    values (uid, b::public.badge_type, now() - interval '90 days' + (random() * interval '20 days'),
            case b when 'id_verified' then 'XX-' || lpad((floor(random() * 9999))::text, 4, '0') end)
    on conflict do nothing;
  end loop;

  if p_type = 'fixit_team' then
    foreach d in array p_days loop
      insert into public.staff_shifts (professional_id, weekday, start_time, end_time)
      values (uid, d, p_start, p_end);
    end loop;
  elsif p_status = 'approved' then
    foreach d in array p_days loop
      insert into public.availability_rules (professional_id, weekday, start_time, end_time, max_bookings_day)
      values (uid, d, p_start, p_end, 4);
    end loop;
  else
    -- Pending pros have uploaded documents waiting for review.
    insert into public.verification_documents (professional_id, doc_type, storage_path) values
      (uid, 'citizenship_front', uid || '/citizenship_front.jpg'),
      (uid, 'citizenship_back',  uid || '/citizenship_back.jpg'),
      (uid, 'trade_certificate', uid || '/trade_certificate.jpg'),
      (uid, 'selfie',            uid || '/selfie.jpg')
    on conflict do nothing;
  end if;
  return uid;
end;
$$;

-- Staff
select pg_temp.demo_user('demo.admin@fixit.test', 'Kiran Neupane',   'admin',       '+9779801000001');
select pg_temp.demo_user('demo.super@fixit.test', 'Sabina Pradhan',  'super_admin', '+9779801000002');

-- 12 approved independent professionals.
-- NOTE for the fallback demo: no independent pro does APPLIANCE REPAIR in
-- BHAKTAPUR, so booking it there always goes to Fixit Team.
select pg_temp.demo_pro('demo.pro@fixit.test', 'Ram Bahadur Thapa', '+9779841000101', 'independent', 'approved',
  array['plumbing'], 'kathmandu', array['Baneshwor', 'Koteshwor', 'Chabahil'], 12, 4.8, 214,
  'Plumber for 12 years. Leaks, blocked drains, tank cleaning and motor repair.',
  array['id_verified', 'trade_certified', 'police_cleared', 'background_checked']);
select pg_temp.demo_pro('sita.maharjan@fixit.test', 'Sita Maharjan', '+9779841000102', 'independent', 'approved',
  array['cleaning'], 'lalitpur', array['Patan', 'Jawalakhel', 'Pulchowk', 'Sanepa'], 6, 4.9, 167,
  'Deep cleaning for homes and offices. I bring my own eco-friendly supplies.',
  array['id_verified', 'police_cleared', 'background_checked']);
select pg_temp.demo_pro('hari.shrestha@fixit.test', 'Hari Prasad Shrestha', '+9779851000103', 'independent', 'approved',
  array['electrical'], 'kathmandu', array['Koteshwor', 'Baneshwor', 'Thamel'], 15, 4.7, 302,
  'Licensed electrician. Wiring, inverters and safe installations.',
  array['id_verified', 'trade_certified', 'police_cleared']);
select pg_temp.demo_pro('bikash.tamang@fixit.test', 'Bikash Tamang', '+9779861000104', 'independent', 'approved',
  array['carpentry'], 'kathmandu', array['Kalanki', 'Kirtipur', 'Thamel'], 9, 4.6, 98,
  'Carpenter: door and window repair, furniture assembly and custom shelves.',
  array['id_verified', 'trade_certified']);
select pg_temp.demo_pro('sunita.gurung@fixit.test', 'Sunita Gurung', '+9779841000105', 'independent', 'approved',
  array['cleaning'], 'kathmandu', array['Maharajgunj', 'Budhanilkantha', 'Chabahil'], 4, 4.8, 76,
  'Home, kitchen and bathroom cleaning. On time, every time.',
  array['id_verified', 'background_checked']);
select pg_temp.demo_pro('rajesh.karki@fixit.test', 'Rajesh Karki', '+9779851000106', 'independent', 'approved',
  array['appliance_repair'], 'lalitpur', array['Jawalakhel', 'Patan', 'Satdobato', 'Imadol'], 11, 4.5, 189,
  'Washing machines, fridges, geysers and TVs. Genuine spare parts only.',
  array['id_verified', 'trade_certified', 'police_cleared']);
select pg_temp.demo_pro('dipendra.rai@fixit.test', 'Dipendra Rai', '+9779861000107', 'independent', 'approved',
  array['moving'], 'bhaktapur', array['Madhyapur Thimi', 'Sallaghari', 'Suryabinayak'], 7, 4.4, 61,
  'Room and house shifting with a team of three and a mini truck.',
  array['id_verified', 'police_cleared'],
  array[0, 1, 2, 3, 4], '08:00', '17:00');
select pg_temp.demo_pro('anil.maharjan@fixit.test', 'Anil Maharjan', '+9779841000108', 'independent', 'approved',
  array['plumbing'], 'lalitpur', array['Pulchowk', 'Patan', 'Sanepa', 'Jawalakhel'], 8, 4.6, 133,
  'Plumbing repairs and new fittings in Lalitpur.',
  array['id_verified', 'trade_certified']);
select pg_temp.demo_pro('krishna.bhattarai@fixit.test', 'Krishna Bhattarai', '+9779851000109', 'independent', 'approved',
  array['electrical', 'plumbing'], 'bhaktapur', array['Durbar Square', 'Suryabinayak', 'Kamalbinayak'], 13, 4.7, 158,
  'Electrical and plumbing for homes in Bhaktapur.',
  array['id_verified', 'trade_certified', 'police_cleared', 'background_checked']);
select pg_temp.demo_pro('mina.lama@fixit.test', 'Mina Lama', '+9779861000110', 'independent', 'approved',
  array['cleaning'], 'kathmandu', array['Thamel', 'Baneshwor', 'Kalanki'], 3, 4.7, 52,
  'Sofa, carpet and deep cleaning.',
  array['id_verified']);
select pg_temp.demo_pro('suresh.magar@fixit.test', 'Suresh Magar', '+9779841000111', 'independent', 'approved',
  array['plumbing', 'carpentry'], 'kathmandu', array['Kirtipur', 'Kalanki'], 5, 4.3, 44,
  'Plumbing and small carpentry jobs in Kirtipur and Kalanki.',
  array['id_verified', 'trade_certified'],
  array[0, 1, 2, 3, 4, 5, 6], '10:00', '19:00');
select pg_temp.demo_pro('prakash.adhikari@fixit.test', 'Prakash Adhikari', '+9779851000112', 'independent', 'approved',
  array['appliance_repair', 'electrical'], 'kathmandu', array['Chabahil', 'Maharajgunj', 'Baneshwor'], 10, 4.6, 120,
  'Appliance and electrical repairs on the north side of Kathmandu.',
  array['id_verified', 'trade_certified', 'police_cleared']);

-- 3 professionals waiting for verification (admin queue demo).
select pg_temp.demo_pro('nabin.poudel@fixit.test', 'Nabin Poudel', '+9779841000201', 'independent', 'pending',
  array['electrical'], 'kathmandu', array['Thamel', 'Maharajgunj'], 2, 0, 0,
  'CTEVT certified electrician, new to Fixit.', array[]::text[]);
select pg_temp.demo_pro('kamala.thapamagar@fixit.test', 'Kamala Thapa Magar', '+9779861000202', 'independent', 'pending',
  array['cleaning'], 'lalitpur', array['Satdobato', 'Imadol'], 5, 0, 0,
  'House cleaning, five years of experience.', array[]::text[]);
select pg_temp.demo_pro('roshan.kc@fixit.test', 'Roshan KC', '+9779851000203', 'independent', 'pending',
  array['appliance_repair'], 'bhaktapur', array['Suryabinayak', 'Kamalbinayak'], 4, 0, 0,
  'Fridge and washing machine technician.', array[]::text[]);

-- 4 Fixit Team professionals (employed by Fixit), covering the whole valley.
select pg_temp.demo_pro('demo.team@fixit.test', 'Bishnu Khadka', '+9779801000301', 'fixit_team', 'approved',
  array['plumbing', 'electrical'], 'kathmandu',
  array['Baneshwor', 'Koteshwor', 'Thamel', 'Maharajgunj', 'Kalanki', 'Chabahil', 'Budhanilkantha', 'Kirtipur'],
  10, 4.8, 140, 'Fixit Team plumber and electrician.',
  array['id_verified', 'trade_certified', 'police_cleared', 'background_checked'],
  array[0, 1, 2, 3, 4, 5, 6], '08:00', '20:00');
select pg_temp.demo_pro('gita.shrestha@fixit.test', 'Gita Shrestha', '+9779801000302', 'fixit_team', 'approved',
  array['cleaning'], 'lalitpur', array['Patan', 'Jawalakhel', 'Pulchowk', 'Sanepa', 'Satdobato', 'Imadol'],
  6, 4.9, 95, 'Fixit Team cleaning specialist.',
  array['id_verified', 'police_cleared', 'background_checked'],
  array[0, 1, 2, 3, 4, 5, 6], '08:00', '18:00');
select pg_temp.demo_pro('manoj.yadav@fixit.test', 'Manoj Yadav', '+9779801000303', 'fixit_team', 'approved',
  array['appliance_repair', 'carpentry'], 'bhaktapur',
  array['Suryabinayak', 'Madhyapur Thimi', 'Kamalbinayak', 'Durbar Square', 'Sallaghari'],
  9, 4.7, 88, 'Fixit Team appliance technician and carpenter.',
  array['id_verified', 'trade_certified', 'police_cleared', 'background_checked'],
  array[0, 1, 2, 3, 4, 5, 6], '08:00', '20:00');
select pg_temp.demo_pro('sagar.basnet@fixit.test', 'Sagar Basnet', '+9779801000304', 'fixit_team', 'approved',
  array['moving', 'plumbing'], 'lalitpur', array['Patan', 'Jawalakhel', 'Satdobato', 'Imadol'],
  7, 4.6, 70, 'Fixit Team mover and plumber.',
  array['id_verified', 'police_cleared', 'background_checked'],
  array[0, 1, 2, 3, 4, 5, 6], '07:00', '19:00');

-- 5 customers with a saved address each.
create or replace function pg_temp.demo_customer(
  p_email text, p_name text, p_phone text, p_language text,
  p_district text, p_area text, p_ward text, p_landmark text
)
returns uuid
language plpgsql
as $$
declare
  uid uuid := pg_temp.demo_user(p_email, p_name, 'customer', p_phone, p_language);
  area public.service_areas;
begin
  select * into area from public.service_areas
   where district = p_district::public.district and name = p_area;
  insert into public.addresses (user_id, label, district, area_id, ward_tole, landmark, lat, lng, is_default)
  values (uid, 'Home', area.district, area.id, p_ward, p_landmark,
          area.lat + (random() - 0.5) * 0.004, area.lng + (random() - 0.5) * 0.004, true)
  on conflict do nothing;
  return uid;
end;
$$;

select pg_temp.demo_customer('demo.customer@fixit.test', 'Aasha Sharma', '+9779841000401', 'en',
  'kathmandu', 'Baneshwor', 'Ward 10, Shantinagar', 'Opposite Everest Bank, blue gate');
select pg_temp.demo_customer('prabin.joshi@fixit.test', 'Prabin Joshi', '+9779851000402', 'ne',
  'lalitpur', 'Jawalakhel', 'Ward 4, Manbhawan', 'Behind Jawalakhel Zoo, yellow house');
select pg_temp.demo_customer('nirmala.pandey@fixit.test', 'Nirmala Pandey', '+9779861000403', 'en',
  'kathmandu', 'Koteshwor', 'Ward 32, Jadibuti', 'Near Jadibuti chowk temple');
select pg_temp.demo_customer('sanjay.bajracharya@fixit.test', 'Sanjay Bajracharya', '+9779841000404', 'ne',
  'lalitpur', 'Patan', 'Ward 16, Mangal Bazaar', 'Two houses after Golden Temple gate');
select pg_temp.demo_customer('pooja.rana@fixit.test', 'Pooja Rana', '+9779851000405', 'en',
  'bhaktapur', 'Suryabinayak', 'Ward 4, Katunje', 'Next to Katunje school, white gate');
