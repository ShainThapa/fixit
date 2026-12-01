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
  ('travel_buffer_minutes',      '30',    'Default gap between a pro''s jobs'),
  ('urgent_fee',                 '300',   'Extra charge (NPR) for urgent / ASAP bookings')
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

-- =============================================================================
-- Customer data (P2/P3/P5): store, promos, vouchers, FAQs, maintenance rules,
-- and booking history for the demo customers so every screen has real data.
-- =============================================================================

insert into public.app_settings (key, value, description) values
  ('delivery_fee',        '100',  'Store delivery fee (NPR)'),
  ('free_delivery_above', '2000', 'Free store delivery from this order value (NPR)'),
  ('auto_dispatch',       'true', 'Assign Fixit Team suggestions automatically')
on conflict (key) do update set value = excluded.value;

insert into public.reward_rules (key, points, per_amount, description) values
  ('store_purchase', 1, 100, '1 point per NPR 100 in the store (on delivery)')
on conflict (key) do update set points = excluded.points;

insert into public.maintenance_rules (service_id, interval_months)
select s.id, m.months from (values
  ('Water tank cleaning', 6), ('Water purifier service', 6), ('Home deep cleaning', 6),
  ('Geyser repair', 12), ('Motor / pump repair', 12), ('Sofa / carpet cleaning', 6),
  ('Inverter / battery', 12)
) as m(name, months) join public.services s on s.name = m.name
on conflict (service_id) do nothing;

insert into public.faqs (question, question_ne, answer, answer_ne, sort_order) values
  ('How are Fixit professionals verified?', 'फिक्सिटका पेशेवरहरू कसरी प्रमाणित हुन्छन्?',
   'We check citizenship, trade certificates (e.g. CTEVT) and, where given, police clearance. Each badge on a profile shows what was checked and when.',
   'हामी नागरिकता, सीप प्रमाणपत्र (जस्तै CTEVT) र प्रहरी प्रतिवेदन जाँच्छौं। प्रोफाइलको हरेक ब्याजले के र कहिले जाँचिएको देखाउँछ।', 1),
  ('What does the warranty cover?', 'वारेन्टीले के समेट्छ?',
   'The work listed in your service record. If the same problem comes back before the expiry date, claim from the record and the professional revisits for free.',
   'तपाईंको सेवा रेकर्डमा लेखिएको काम। म्याद सकिनुअघि उही समस्या फेरि आए रेकर्डबाट दाबी गर्नुहोस्, पेशेवर निःशुल्क फेरि आउनुहुन्छ।', 2),
  ('Can I cancel a booking?', 'बुकिङ रद्द गर्न मिल्छ?',
   'Yes. Cancelling is free until a professional accepts. After that a small cancellation fee applies, shown before you confirm.',
   'मिल्छ। पेशेवरले स्वीकार नगरेसम्म रद्द गर्न निःशुल्क छ। त्यसपछि सानो शुल्क लाग्छ, पुष्टि गर्नुअघि देखाइन्छ।', 3),
  ('What is Fixit Team?', 'फिक्सिट टिम के हो?',
   'Professionals employed and trained by Fixit. If no independent professional is free, a Fixit Team member comes instead, and Fixit provides the warranty.',
   'फिक्सिटले नियुक्त र तालिम दिएका पेशेवर। स्वतन्त्र पेशेवर नभेटिए फिक्सिट टिम आउँछ र वारेन्टी फिक्सिटले दिन्छ।', 4),
  ('How do I pay?', 'भुक्तानी कसरी गर्ने?',
   'Pay cash after the job, or with eSewa or Khalti. Online payments are a demo in this version.',
   'काम सकिएपछि नगद, वा eSewa / Khalti बाट। यो संस्करणमा अनलाइन भुक्तानी डेमो मात्र हो।', 5),
  ('How do reward points work?', 'रिवार्ड पोइन्ट कसरी काम गर्छ?',
   'Earn 1 point per NPR 100 on completed jobs and store orders, and 20 points for a verified review. Spend them on vouchers or at store checkout.',
   'पूरा भएका काम र स्टोर अर्डरमा प्रति रु १०० मा १ पोइन्ट, र प्रमाणित समीक्षामा २० पोइन्ट पाउनुहुन्छ। भाउचर वा स्टोर चेकआउटमा प्रयोग गर्नुहोस्।', 6);

insert into public.promo_codes (code, kind, amount, max_discount, usage_limit, expires_at) values
  ('FIXIT10',    'percent', 10,  300, 500, now() + interval '90 days'),
  ('WELCOME100', 'fixed',   100, null, 1000, now() + interval '180 days')
on conflict (code) do nothing;

insert into public.reward_catalog (kind, title, title_ne, description, description_ne, value, points_cost, category_id, min_tier, sort_order)
select r.kind, r.title, r.title_ne, r.descr, r.descr_ne, r.value, r.cost,
       (select id from public.categories where slug = r.cat), r.tier, r.sort
from (values
  ('booking', 'रु 150 off any plumbing job', 'प्लम्बिङ काममा रु १५० छुट', 'Leaks, pipes, tanks and taps.', 'चुहावट, पाइप, ट्याङ्की र धारा।', 150, 100, 'plumbing', null, 1),
  ('store',   'रु 200 off store orders', 'स्टोर अर्डरमा रु २०० छुट', 'Tools, fittings and cleaning supplies.', 'औजार, फिटिङ र सफाइ सामग्री।', 200, 150, null, null, 2),
  ('booking', 'रु 100 off any service', 'जुनसुकै सेवामा रु १०० छुट', 'Use on your next booking.', 'अर्को बुकिङमा प्रयोग गर्नुहोस्।', 100, 80, null, null, 3),
  ('booking', 'रु 500 off home deep cleaning', 'घर गहिरो सफाइमा रु ५०० छुट', 'For Silver members and above.', 'सिल्भर वा माथिका सदस्यका लागि।', 500, 300, 'cleaning', 'silver', 4)
) as r(kind, title, title_ne, descr, descr_ne, value, cost, cat, tier, sort);

insert into public.product_categories (name, name_ne, sort_order) values
  ('Taps & fittings',   'धारा र फिटिङ',     1),
  ('Wires & switches',  'तार र स्विच',      2),
  ('Cleaning supplies', 'सफाइ सामग्री',     3),
  ('Small tools',       'साना औजार',        4)
on conflict (name) do nothing;

insert into public.products (category_id, name, name_ne, description, price, stock)
select c.id, p.name, p.name_ne, p.descr, p.price, p.stock
from (values
  ('Taps & fittings', 'Chrome bib tap (½")', 'क्रोम धारा (½")', 'Brass body, quarter-turn ceramic disc. Fits standard ½" wall points.', 650, 40),
  ('Taps & fittings', 'PVC pipe fittings set (pack of 10)', 'PVC पाइप फिटिङ (१० वटा)', 'Elbows, tees and sockets for ½" and ¾" PVC pipes.', 480, 60),
  ('Taps & fittings', 'Teflon thread seal tape (pack of 3)', 'टेफ्लन टेप (३ वटा)', '12 m rolls. Stops leaks at threaded joints.', 120, 120),
  ('Taps & fittings', 'Flexible connection pipe 18"', 'फ्लेक्सिबल पाइप १८"', 'Stainless steel braided hose for basins and geysers.', 350, 45),
  ('Taps & fittings', 'Angle valve (½")', 'एङ्गल भल्भ (½")', 'Isolates water to a tap or toilet cistern.', 420, 30),
  ('Taps & fittings', 'Waterproof silicone sealant 280 ml', 'वाटरप्रुफ सिलिकन सिलेन्ट', 'Anti-fungal sealant for sinks, tiles and window frames.', 550, 4),
  ('Wires & switches', '2.5 mm copper wire (10 m)', '२.५ mm तामाको तार (१० मिटर)', 'ISI-marked FR PVC insulated wire for sockets and ACs.', 1250, 25),
  ('Wires & switches', 'Modular switch 6A (pack of 5)', 'मोड्युलर स्विच ६A (५ वटा)', 'One-way switches, fits standard plates.', 600, 50),
  ('Wires & switches', '5-pin 16A socket', '५ पिन १६A सकेट', 'For geysers, irons and heaters.', 280, 40),
  ('Wires & switches', 'LED bulb 12W (pack of 4)', 'LED बल्ब १२W (४ वटा)', 'Cool daylight, 2-year replacement warranty.', 900, 70),
  ('Wires & switches', 'MCB 32A double pole', 'MCB ३२A डबल पोल', 'Protects your main line from overload and short circuits.', 1100, 15),
  ('Cleaning supplies', 'Bathroom cleaner 1 L', 'बाथरुम क्लिनर १ लिटर', 'Removes hard-water stains and soap scum.', 320, 80),
  ('Cleaning supplies', 'Floor cleaner concentrate 2 L', 'भुइँ क्लिनर २ लिटर', 'Pine scent, makes 100 L of cleaning solution.', 540, 60),
  ('Cleaning supplies', 'Microfibre cloths (pack of 6)', 'माइक्रोफाइबर कपडा (६ वटा)', 'Lint-free, for glass, steel and wood.', 450, 90),
  ('Cleaning supplies', 'Drain cleaner granules 500 g', 'ढल सफा गर्ने दाना ५०० ग्राम', 'Clears grease and hair blockages in 30 minutes.', 380, 3),
  ('Cleaning supplies', 'Water tank cleaning kit', 'पानी ट्याङ्की सफाइ किट', 'Brush, disinfectant and gloves for a 1000 L tank.', 1450, 20),
  ('Small tools', 'Adjustable wrench 10"', 'एडजस्टेबल रेन्च १०"', 'Chrome vanadium steel with a soft grip.', 750, 35),
  ('Small tools', 'Screwdriver set (12-in-1)', 'स्क्रुड्राइभर सेट (१२-इन-१)', 'Magnetic bits: flat, Phillips and Torx.', 990, 40),
  ('Small tools', 'Voltage tester pen', 'भोल्टेज टेस्टर पेन', 'Non-contact, 90–1000 V AC with a beep and light.', 520, 55),
  ('Small tools', 'Plunger with long handle', 'प्लन्जर', 'Heavy rubber cup for sinks and toilets.', 400, 0)
) as p(cat, name, name_ne, descr, price, stock)
join public.product_categories c on c.name = p.cat;

-- ------------------------------------------------------- booking history -----
-- Creates a booking (and, if completed, its record, payment, points and an
-- optional review). Times are relative to now() so the demo stays fresh.
create or replace function pg_temp.demo_job(
  p_customer text, p_pro text, p_service text, p_start timestamptz, p_status text,
  p_labour int default 0, p_parts jsonb default '[]', p_visit int default 0,
  p_warranty_days int default null, p_scope text[] default '{}', p_scope_text text default null,
  p_rating int default null, p_review text default null, p_tags text[] default '{}',
  p_chips text[] default '{}', p_problem text default null, p_payment text default 'cash'
)
returns uuid
language plpgsql
as $$
declare
  cust uuid := md5(p_customer)::uuid;
  pro uuid := md5(p_pro)::uuid;
  svc public.services;
  addr public.addresses;
  team boolean;
  bid uuid;
  rid uuid;
  parts_total int := 0;
  part jsonb;
  total int;
  wdays int;
begin
  select * into svc from public.services where name = p_service;
  select * into addr from public.addresses where user_id = cust and is_default;
  select pro_type = 'fixit_team' into team from public.professionals where id = pro;

  insert into public.bookings (customer_id, pro_id, service_id, status, fulfilment_type, fallback_reason,
                               scheduled_start, scheduled_end, problem_chips, problem_text,
                               estimated_min, estimated_max, payment_method, area_id, landmark,
                               created_at, cancel_reason)
  values (cust, pro, svc.id, p_status::public.booking_status,
          case when team then 'fixit_team'::public.fulfilment_type else 'marketplace'::public.fulfilment_type end,
          case when team then 'no_availability'::public.fallback_reason end,
          p_start, p_start + interval '2 hours', p_chips, p_problem, svc.price_min, svc.price_max,
          p_payment::public.payment_method, addr.area_id, addr.landmark, p_start - interval '1 day',
          case when p_status = 'cancelled_by_customer' then 'Fixed it myself' end)
  returning id into bid;

  insert into public.booking_addresses (booking_id, district, ward_tole, landmark, lat, lng)
  values (bid, addr.district, addr.ward_tole, addr.landmark, addr.lat, addr.lng);

  -- Status history so the timeline looks real.
  insert into public.booking_status_events (booking_id, from_status, to_status, created_at)
  select bid, null, 'requested', p_start - interval '1 day';
  if p_status not in ('requested', 'cancelled_by_customer') then
    insert into public.booking_status_events (booking_id, from_status, to_status, created_at)
    select bid, e.f::public.booking_status, e.t::public.booking_status, e.at
      from (values
        (1, 'requested', 'accepted', p_start - interval '23 hours'),
        (2, 'accepted', 'on_the_way', p_start - interval '20 minutes'),
        (3, 'on_the_way', 'arrived', p_start),
        (4, 'arrived', 'in_progress', p_start + interval '5 minutes'),
        (5, 'in_progress', 'completed', p_start + interval '100 minutes')) e(n, f, t, at)
     where e.n <= case p_status when 'accepted' then 1 when 'on_the_way' then 2 when 'arrived' then 3
                                 when 'in_progress' then 4 else 5 end;
  elsif p_status = 'cancelled_by_customer' then
    insert into public.booking_status_events (booking_id, from_status, to_status, created_at)
    values (bid, 'requested', 'cancelled_by_customer', p_start - interval '20 hours');
  end if;

  if p_status in ('accepted', 'on_the_way', 'arrived', 'in_progress', 'completed') then
    insert into public.conversations (booking_id, customer_id, pro_id, closed_at)
    values (bid, cust, pro, null);
  end if;

  if p_status = 'completed' then
    for part in select * from jsonb_array_elements(p_parts) loop
      parts_total := parts_total + (part ->> 'qty')::int * (part ->> 'price')::int;
    end loop;
    total := p_labour + p_visit + parts_total;
    wdays := coalesce(p_warranty_days, svc.default_warranty_days);
    insert into public.service_records (booking_id, customer_id, professional_id, service_id, invoice_no,
                                        scope_chips, scope_text, labour_charge, visit_charge, parts_total,
                                        total, pro_notes, warranty_days, warranty_expires_at,
                                        warranty_by_fixit, payment_method, completed_at, created_at)
    values (bid, cust, pro, svc.id,
            'FX-' || extract(year from p_start)::int || '-' || lpad(nextval('public.invoice_seq')::text, 6, '0'),
            p_scope, p_scope_text, p_labour, p_visit, parts_total, total,
            case when team then 'Fixit Team job. Warranty provided by Fixit.' else 'Tested after the repair; no leaks or faults.' end,
            wdays, p_start + interval '100 minutes' + make_interval(days => wdays), team,
            p_payment::public.payment_method, p_start + interval '100 minutes', p_start + interval '100 minutes')
    returning id into rid;
    for part in select * from jsonb_array_elements(p_parts) loop
      insert into public.record_parts (record_id, name, qty, unit_price)
      values (rid, part ->> 'name', (part ->> 'qty')::int, (part ->> 'price')::int);
    end loop;
    insert into public.payments (booking_id, payer_id, method, amount, status, provider_ref, created_at)
    values (bid, cust, p_payment::public.payment_method, total, 'succeeded',
            case when p_payment <> 'cash' then 'MOCK-' || upper(substr(md5(bid::text), 1, 8)) end,
            p_start + interval '100 minutes');
    insert into public.reward_ledger (user_id, points, reason, booking_id, created_at)
    values (cust, total / 100, 'booking_completed', bid, p_start + interval '100 minutes');
    update public.conversations set closed_at = p_start + interval '3 days' where booking_id = bid
      and p_start < now() - interval '3 days';
    if p_rating is not null then
      insert into public.reviews (booking_id, direction, reviewer_id, reviewee_id, rating, tags, body, created_at)
      values (bid, 'customer_to_pro', cust, pro, p_rating, p_tags, p_review, p_start + interval '1 day');
      insert into public.reward_ledger (user_id, points, reason, booking_id, created_at)
      values (cust, 20, 'verified_review', bid, p_start + interval '1 day');
    end if;
  end if;
  return bid;
end;
$$;

-- Seeded ratings already reflect each pro's history, so don't recompute
-- them from the handful of demo reviews.
alter table public.reviews disable trigger reviews_refresh_rating;

do $$
declare
  t timestamptz := date_trunc('hour', now());
  live uuid;
  b uuid;
  rec uuid;
  aasha uuid := md5('demo.customer@fixit.test')::uuid;
  ram uuid := md5('demo.pro@fixit.test')::uuid;
  conv uuid;
begin
  -- Aasha (demo customer, Baneshwor): one job live, one tomorrow, records
  -- with active / expiring / expired warranties, an open claim, a cancellation.
  live := pg_temp.demo_job('demo.customer@fixit.test', 'demo.pro@fixit.test', 'Leaking tap',
    t - interval '10 minutes' + interval '30 minutes', 'on_the_way',
    p_chips => array['leaking', 'dripping'], p_problem => 'Kitchen tap drips all night, even when fully closed.');
  insert into public.pro_locations (booking_id, professional_id, lat, lng)
  select live, ram, a.lat + 0.008, a.lng - 0.006 from public.service_areas a where a.name = 'Baneshwor';
  select id into conv from public.conversations where booking_id = live;
  insert into public.messages (conversation_id, sender_id, body, created_at, read_at) values
    (conv, ram, 'Namaste! I have the washers and a spare cartridge with me.', now() - interval '25 minutes', now() - interval '20 minutes'),
    (conv, aasha, 'Great, the blue gate opposite Everest Bank.', now() - interval '18 minutes', now() - interval '17 minutes'),
    (conv, ram, 'Leaving Koteshwor now, about 15 minutes.', now() - interval '12 minutes', null);

  b := pg_temp.demo_job('demo.customer@fixit.test', 'hari.shrestha@fixit.test', 'Switch / socket repair',
    t + interval '1 day' + interval '2 hours', 'accepted',
    p_chips => array['sparking'], p_problem => 'Bedroom socket sparks when the heater is plugged in.',
    p_payment => 'esewa');

  rec := (select pg_temp.demo_job('demo.customer@fixit.test', 'demo.pro@fixit.test', 'Pipe burst',
    t - interval '20 days', 'completed', 1800, '[{"name": "CPVC pipe ¾\" (2 m)", "qty": 1, "price": 420}, {"name": "CPVC coupler ¾\"", "qty": 2, "price": 90}]',
    300, 60, array['pipe replaced', 'joint sealed', 'pressure tested'],
    'Replaced 2 m of burst CPVC pipe under the kitchen sink and pressure-tested the line.',
    5, 'Came within the hour and fixed it properly. Very clean work.', array['on_time', 'clean_work', 'polite']));

  perform pg_temp.demo_job('demo.customer@fixit.test', 'hari.shrestha@fixit.test', 'Fan / light install',
    t - interval '26 days', 'completed', 900, '[{"name": "Ceiling fan hook", "qty": 1, "price": 150}]', 0, 30,
    array['fan installed', 'regulator wired'], 'Installed a new ceiling fan in the living room with a step regulator.',
    p_payment => 'khalti');

  b := pg_temp.demo_job('demo.customer@fixit.test', 'demo.team@fixit.test', 'Wiring fault',
    t - interval '40 days', 'completed', 2500, '[{"name": "MCB 16A", "qty": 1, "price": 650}, {"name": "2.5 mm wire (5 m)", "qty": 1, "price": 600}]',
    0, 60, array['faulty MCB replaced', 'loose neutral fixed'], 'Main board kept tripping. Replaced the MCB and re-terminated the neutral.',
    4, 'Fixit Team came the same evening when nobody else was free.', array['on_time', 'fair_price']);

  perform pg_temp.demo_job('demo.customer@fixit.test', 'demo.pro@fixit.test', 'Water tank cleaning',
    t - interval '330 days', 'completed', 2200, '[]', 0, 7, array['tank drained', 'disinfected'],
    'Cleaned and disinfected the 1000 L rooftop tank.',
    5, 'Water is clear again.', array['clean_work']);

  perform pg_temp.demo_job('demo.customer@fixit.test', 'mina.lama@fixit.test', 'Bathroom cleaning',
    t - interval '400 days', 'completed', 1800, '[]', 0, 3, array['tiles scrubbed', 'fittings descaled'], null,
    4, 'Good job on the tiles.', array['polite']);

  perform pg_temp.demo_job('demo.customer@fixit.test', 'bikash.tamang@fixit.test', 'Door / window repair',
    t - interval '6 days', 'cancelled_by_customer', p_chips => array['stuck'], p_problem => 'Balcony door is stuck.');

  -- The open warranty claim (on the Fixit Team wiring job).
  insert into public.warranty_claims (record_id, customer_id, professional_id, description, preferred_start,
                                      status, respond_by, created_at)
  select r.id, aasha, r.professional_id, 'The breaker tripped twice again this week when the geyser is on.',
         t + interval '2 days' + interval '1 hour', 'submitted', now() + interval '20 hours', now() - interval '4 hours'
    from public.service_records r where r.booking_id = b;

  -- Points: a redemption and an unused store voucher.
  insert into public.user_vouchers (user_id, catalog_id, kind, value, redeemed_at)
  select aasha, id, kind, value, now() - interval '10 days' from public.reward_catalog where sort_order = 2;
  insert into public.reward_ledger (user_id, points, reason, created_at)
  select aasha, -points_cost, 'voucher:' || id, now() - interval '10 days' from public.reward_catalog where sort_order = 2;
  insert into public.reward_ledger (user_id, points, reason, created_at)
  values (aasha, 100, 'welcome_bonus', now() - interval '120 days'),
         (aasha, 150, 'referral', now() - interval '60 days');

  -- Store orders: one on the way, one delivered.
  with o as (
    insert into public.orders (user_id, status, payment_method, subtotal, total, delivery_fee, delivery_address_id, created_at)
    select aasha, 'out_for_delivery', 'cash', 770, 870, 100, a.id, now() - interval '3 hours'
      from public.addresses a where a.user_id = aasha and a.is_default
    returning id)
  insert into public.order_items (order_id, product_id, name, qty, unit_price)
  select o.id, p.id, p.name, q.qty, p.price from o, (values ('Teflon thread seal tape (pack of 3)', 1), ('Chrome bib tap (½")', 1)) q(name, qty)
    join public.products p on p.name = q.name;
  with o as (
    insert into public.orders (user_id, status, payment_method, subtotal, total, delivery_fee, delivery_address_id, created_at, delivered_at)
    select aasha, 'delivered', 'esewa', 2150, 2150, 0, a.id, now() - interval '15 days', now() - interval '14 days'
      from public.addresses a where a.user_id = aasha and a.is_default
    returning id)
  insert into public.order_items (order_id, product_id, name, qty, unit_price)
  select o.id, p.id, p.name, q.qty, p.price from o, (values ('Bathroom cleaner 1 L', 2), ('Water tank cleaning kit', 1)) q(name, qty)
    join public.products p on p.name = q.name;

  insert into public.notifications (user_id, kind, title, body, data, created_at, read_at) values
    (aasha, 'booking_on_the_way', 'Ram is on the way', 'Booking for Leaking tap. Track him live.', jsonb_build_object('booking_id', live), now() - interval '20 minutes', null),
    (aasha, 'warranty_expiring', 'Warranty ending soon', 'Your Fan / light install warranty ends in 4 days.', '{}', now() - interval '1 day', null),
    (aasha, 'booking_accepted', 'Hari accepted your booking', 'Switch / socket repair, tomorrow.', '{}', now() - interval '2 hours', now() - interval '1 hour'),
    (aasha, 'promo_store', 'रु 100 off your first store order', 'Use code WELCOME100 at checkout.', '{}', now() - interval '3 days', now() - interval '2 days');

  -- Other customers: history and reviews for more professionals.
  perform pg_temp.demo_job('prabin.joshi@fixit.test', 'sita.maharjan@fixit.test', 'Home deep cleaning',
    t - interval '35 days', 'completed', 6500, '[]', 0, 3, array['2BHK deep clean'], null,
    5, 'Sita didi was thorough and brought her own supplies.', array['clean_work', 'on_time']);
  perform pg_temp.demo_job('prabin.joshi@fixit.test', 'rajesh.karki@fixit.test', 'Washing machine repair',
    t - interval '80 days', 'completed', 1500, '[{"name": "Drain pump", "qty": 1, "price": 1800}]', 300, 30,
    array['drain pump replaced'], null, 4, 'Fixed, but came 30 minutes late.', array['fair_price']);
  perform pg_temp.demo_job('nirmala.pandey@fixit.test', 'demo.pro@fixit.test', 'Blocked drain',
    t - interval '12 days', 'completed', 1200, '[]', 0, 15, array['drain cleared'], null,
    5, 'Ram dai explained everything. Highly recommended.', array['polite', 'fair_price']);
  perform pg_temp.demo_job('nirmala.pandey@fixit.test', 'hari.shrestha@fixit.test', 'Inverter / battery',
    t - interval '50 days', 'completed', 1500, '[]', 0, 30, array['battery water topped up', 'terminals cleaned'], null,
    5, 'Backup time doubled.', array['on_time']);
  perform pg_temp.demo_job('sanjay.bajracharya@fixit.test', 'anil.maharjan@fixit.test', 'Leaking tap',
    t - interval '18 days', 'completed', 600, '[{"name": "Tap washer set", "qty": 1, "price": 80}]', 0, 30,
    array['washers replaced'], null, 4, 'Quick fix.', array['on_time']);
  perform pg_temp.demo_job('pooja.rana@fixit.test', 'manoj.yadav@fixit.test', 'Refrigerator repair',
    t - interval '9 days', 'completed', 2000, '[{"name": "Thermostat", "qty": 1, "price": 1400}]', 0, 30,
    array['thermostat replaced', 'gas pressure checked'], null, 5, 'Fixit Team was very professional.', array['clean_work', 'polite']);
  perform pg_temp.demo_job('pooja.rana@fixit.test', 'krishna.bhattarai@fixit.test', 'Geyser repair',
    t - interval '70 days', 'completed', 1400, '[]', 0, 30, array['element replaced'], null,
    3, 'Work was fine, communication could be better.', array[]::text[]);
end $$;

alter table public.reviews enable trigger reviews_refresh_rating;

-- =============================================================================
-- Professional demo data: holidays, a waiting request and a warranty claim
-- for Ram (demo.pro), and a paid-out week.
-- =============================================================================

-- Public holidays a pro can add as days off (fixed BS dates, converted to AD).
insert into public.public_holidays (day, name, name_ne) values
  ('2026-12-25', 'Christmas', 'क्रिसमस'),
  ('2027-01-11', 'Prithvi Jayanti', 'पृथ्वी जयन्ती'),
  ('2027-01-15', 'Maghe Sankranti', 'माघे संक्रान्ति'),
  ('2027-02-19', 'Democracy Day', 'प्रजातन्त्र दिवस'),
  ('2027-04-14', 'Nepali New Year', 'नयाँ वर्ष'),
  ('2027-05-29', 'Republic Day', 'गणतन्त्र दिवस'),
  ('2027-09-20', 'Constitution Day', 'संविधान दिवस')
on conflict (day) do nothing;

do $$
declare
  t timestamptz := date_trunc('hour', now());
  ram uuid := md5('demo.pro@fixit.test')::uuid;
  nirmala uuid := md5('nirmala.pandey@fixit.test')::uuid;
  b uuid;
  rec public.service_records;
begin
  -- A new request waiting for Ram (long expiry so it survives a demo).
  b := pg_temp.demo_job('nirmala.pandey@fixit.test', 'demo.pro@fixit.test', 'Motor / pump repair',
    ((now() at time zone 'Asia/Kathmandu')::date + 1 + time '11:00') at time zone 'Asia/Kathmandu', 'requested',
    p_chips => array['no pressure', 'noise'], p_problem => 'Rooftop pump hums but water does not reach the tank.');
  update public.bookings set pro_id = null, urgent = true where id = b;
  insert into public.booking_request_offers (booking_id, professional_id, rank, expires_at)
  values (b, ram, 1, now() + interval '6 hours');
  insert into public.notifications (user_id, kind, title, body, data)
  values (ram, 'job_request', 'New job request', 'Motor / pump repair in Koteshwor is waiting for your answer.',
          jsonb_build_object('booking_id', b));

  -- An open warranty claim on Ram's blocked-drain job for Nirmala.
  select r.* into rec from public.service_records r
    join public.services s on s.id = r.service_id
   where r.customer_id = nirmala and r.professional_id = ram and s.name = 'Blocked drain';
  insert into public.warranty_claims (record_id, customer_id, professional_id, description, preferred_start,
                                      status, respond_by, created_at)
  values (rec.id, nirmala, ram, 'Kitchen drain is slow again and smells after two weeks.',
          t + interval '2 days' + interval '2 hours', 'submitted', now() + interval '22 hours', now() - interval '2 hours');

  -- Last month's payout, marked paid by the admin.
  insert into public.payouts (professional_id, period_start, period_end, gross, commission, net, paid_at)
  values (ram, (now() - interval '37 days')::date, (now() - interval '30 days')::date, 2200, 330, 1870,
          now() - interval '28 days');
end $$;

-- =============================================================================
-- User-study demo data (P01–P05) so the admin "User study" page and its CSV
-- export can be shown before real sessions are run. DEMO DATA, NOT RESULTS.
-- =============================================================================
do $$
declare
  s uuid;
  p record;
  t record;
begin
  for p in select * from (values
    ('P01', 'Redmi Note 12', array[4,2,5,1,4,2,5,1,4,2]::smallint[], 'Warranty in one place', 'Choosing a time slot', 'Yes, no more calling around'),
    ('P02', 'Samsung A14',   array[5,1,4,2,5,1,4,2,5,1]::smallint[], 'Seeing what was verified', 'Nothing really', 'Yes'),
    ('P03', 'iPhone 11',     array[4,2,4,2,4,3,4,2,3,2]::smallint[], 'Live tracking', 'Where to find old invoices', 'Maybe, for bigger jobs'),
    ('P04', 'Redmi 10C',     array[3,3,4,2,3,2,4,3,3,3]::smallint[], 'Nepali language', 'Too many steps to claim', 'Probably'),
    ('P05', 'Pixel 6a',      array[5,1,5,1,4,1,5,2,5,1]::smallint[], 'Fixit Team when nobody is free', 'Reward points rules', 'Yes')
  ) as v(code, device, answers, liked, confusing, would_use) loop
    insert into public.study_sessions (participant_code, device, app_version, started_at, ended_at)
    values (p.code, p.device, '0.1.0', now() - interval '3 days', now() - interval '3 days' + interval '25 minutes')
    returning id into s;
    insert into public.study_sus_responses (session_id, answers) values (s, p.answers);
    insert into public.study_feedback (session_id, liked, confusing, would_use) values (s, p.liked, p.confusing, p.would_use);
    for t in select * from (values
      ('book_plumber', 70 + floor(random() * 90)::int, 'success'),
      ('claim_warranty', 50 + floor(random() * 80)::int, case when p.code = 'P04' then 'assisted' else 'success' end),
      ('set_availability', 40 + floor(random() * 60)::int, 'success'),
      ('accept_complete', 120 + floor(random() * 120)::int, case when p.code = 'P03' then 'fail' else 'success' end)
    ) as x(task, secs, outcome) loop
      insert into public.study_task_results (session_id, task_key, started_at, ended_at, outcome, error_count, tap_count)
      values (s, t.task, now() - interval '3 days', now() - interval '3 days' + make_interval(secs => t.secs), t.outcome,
              floor(random() * 3)::int, 8 + floor(random() * 15)::int);
    end loop;
  end loop;
end $$;

-- More trades and services, and the named places inside each service area
-- (defined in migration 20261126000015; the seed runs after migrations).
select public.seed_catalogue_and_places();

-- Product illustrations (migration 20261127000018; files uploaded by
-- supabase/product-images/upload.sh).
select public.seed_product_images();
