-- Places, more trades, admin-approved area changes, and specific services.
--
-- 1. Localities: the many named places inside each service area (Dhapakhel,
--    Kupondole, Gongabu, ...). Customers type any place; the app suggests
--    these and fills in the service area, which matching still uses.
--    addresses.locality keeps the place name the customer typed.
-- 2. More trades and services. Added by an idempotent function that runs here
--    (hosted databases are already seeded) and again at the end of seed.sql
--    (on a local reset the seed runs after the migrations).
-- 3. Approved pros change their service areas through a request an admin
--    approves; they can no longer edit professional_areas directly.
-- 4. Pros can offer only some services inside a trade (professional_services).

-- ------------------------------------------------------------ 1. places ----
create table public.localities (
  id       serial primary key,
  district public.district not null,
  name     text not null,
  name_ne  text,
  area_id  int not null references public.service_areas (id) on delete cascade,
  unique (district, name)
);
create index localities_area_idx on public.localities (area_id);
alter table public.localities enable row level security;
create policy "localities: read" on public.localities for select using (true);
create policy "localities: admin" on public.localities for all
  using (public.is_admin()) with check (public.is_admin());

alter table public.addresses
  add column locality text check (locality is null or char_length(locality) between 1 and 120);

drop function public.complete_onboarding(
  public.user_role, text, text, text, public.district, int, text, text, double precision, double precision
);

create or replace function public.complete_onboarding(
  p_role      public.user_role,
  p_full_name text,
  p_phone     text,
  p_language  text,
  p_district  public.district,
  p_area_id   int,
  p_ward_tole text,
  p_landmark  text,
  p_lat       double precision default null,
  p_lng       double precision default null,
  p_locality  text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  current_profile public.profiles;
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if p_role not in ('customer', 'professional') then
    raise exception 'Role must be customer or professional' using errcode = '22023';
  end if;
  if char_length(trim(p_full_name)) < 2 then
    raise exception 'Name is required' using errcode = '22023';
  end if;

  select * into current_profile from public.profiles where id = uid for update;
  if current_profile.onboarded_at is not null then
    raise exception 'Profile already set up' using errcode = '22023';
  end if;

  -- Trusted change of role/onboarded_at (see protect_profile_columns).
  perform set_config('app.bypass_protect', 'on', true);
  update public.profiles
     set role = p_role,
         full_name = trim(p_full_name),
         phone = p_phone,
         language = p_language,
         onboarded_at = now()
   where id = uid;
  perform set_config('app.bypass_protect', 'off', true);

  insert into public.addresses (user_id, label, district, area_id, locality, ward_tole, landmark, lat, lng, is_default)
  values (uid, 'Home', p_district, p_area_id, nullif(trim(p_locality), ''), trim(p_ward_tole), trim(p_landmark),
          p_lat, p_lng, true);

  if p_role = 'professional' then
    insert into public.professionals (id, base_area_id)
    values (uid, p_area_id)
    on conflict (id) do nothing;
    if p_area_id is not null then
      insert into public.professional_areas (professional_id, area_id)
      values (uid, p_area_id)
      on conflict do nothing;
    end if;
  end if;
end;
$$;
revoke execute on function public.complete_onboarding from anon;

-- ------------------------------------------- 2. trades, services, places ---
create or replace function public.seed_catalogue_and_places()
returns void
language plpgsql
set search_path = ''
as $$
begin
  insert into public.categories (slug, name, name_ne, icon, sort_order) values
    ('painting',     'Painting',          'रङरोगन',              'format_paint', 7),
    ('pest_control', 'Pest control',      'कीट नियन्त्रण',        'pest_control', 8),
    ('masonry',      'Masonry & tiling',  'डकर्मी र टायल',        'construction', 9),
    ('security',     'CCTV & security',   'सीसीटीभी र सुरक्षा',    'videocam',     10),
    ('computer',     'Computer & Wi-Fi',  'कम्प्युटर र वाइफाइ',    'computer',     11),
    ('gardening',    'Gardening',         'बगैँचा',               'yard',         12)
  on conflict (slug) do nothing;

  insert into public.services (category_id, name, name_ne, price_min, price_max, default_warranty_days, quick_chips, sort_order)
  select c.id, s.name, s.name_ne, s.min, s.max, s.warranty, s.chips, s.sort
  from (values
    -- More services in the existing trades.
    ('plumbing', 'Toilet / commode repair',      'ट्वाइलेट / कमोड मर्मत',        800,  3000, 30, array['leaking','not flushing','blocked'], 7),
    ('plumbing', 'Geyser / water heater install','गिजर जडान',                  1500,  5000, 60, array['new install','replace old'], 8),
    ('plumbing', 'Bathroom fittings install',    'बाथरुम फिटिङ जडान',           1000,  6000, 30, array['shower','basin','tap set'], 9),
    ('electrical', 'MCB / DB board repair',       'एमसीबी / डीबी बोर्ड मर्मत',     1000,  4000, 30, array['tripping','burning smell','no power'], 6),
    ('electrical', 'Solar panel service',         'सोलार प्यानल सर्भिस',          2000, 10000, 60, array['low output','cleaning','battery'], 7),
    ('electrical', 'Earthing & wiring check',     'अर्थिङ र वायरिङ जाँच',          2000,  8000, 30, array['shock','old wiring','new house'], 8),
    ('cleaning', 'Move-in / move-out cleaning',   'सर्ने बेलाको सफाइ',             4000, 15000,  7, array['empty house','deep clean'], 5),
    ('cleaning', 'Window & glass cleaning',       'झ्याल र सिसा सफाइ',            1500,  5000,  7, array['inside','outside','high windows'], 6),
    ('cleaning', 'Office cleaning',               'अफिस सफाइ',                   3000, 15000,  7, array['one-time','weekly'], 7),
    ('carpentry', 'Bed / wardrobe repair',        'खाट / दराज मर्मत',             1000,  5000, 30, array['broken hinge','sliding door','creaking'], 5),
    ('carpentry', 'Modular kitchen work',         'मोड्युलर किचेन काम',          20000,150000, 90, array['new kitchen','cabinet repair'], 6),
    ('carpentry', 'Lock & handle replacement',    'ताल्चा र ह्यान्डल फेर्ने',          500,  2000, 30, array['door lock','cupboard lock'], 7),
    ('appliance_repair', 'AC repair & service',   'एसी मर्मत र सर्भिस',           1500,  6000, 30, array['not cooling','gas refill','servicing'], 6),
    ('appliance_repair', 'Microwave / oven repair','माइक्रोवेभ / ओभन मर्मत',        800,  3000, 30, array['not heating','sparking'], 7),
    ('appliance_repair', 'Gas stove repair',      'ग्यास चुलो मर्मत',               500,  2000, 30, array['low flame','gas smell','burner'], 8),
    ('appliance_repair', 'Kitchen chimney cleaning','किचेन चिम्नी सफाइ',            1500,  4000, 15, array['oily','noisy','low suction'], 9),
    ('moving', 'Packing service',                 'प्याकिङ सेवा',                 2000,  8000,  7, array['boxes','fragile items'], 5),
    ('moving', 'Furniture dismantle & reassembly','फर्निचर खोल्ने र जोड्ने',          1500,  6000, 15, array['bed','wardrobe','table'], 6),
    -- New trades.
    ('painting', 'Interior wall painting',        'भित्री भित्ता रङ',              8000, 40000, 90, array['one room','whole house','ceiling'], 1),
    ('painting', 'Exterior painting',             'बाहिरी रङ',                  15000, 80000, 90, array['front wall','whole house'], 2),
    ('painting', 'Waterproofing / damp fix',      'वाटरप्रुफिङ / चिस्यान',         5000, 30000, 180, array['roof leak','wall damp','terrace'], 3),
    ('painting', 'Wall putty & touch-up',         'पुट्टी र टच-अप',              2000, 10000, 30, array['cracks','patches'], 4),
    ('pest_control', 'Cockroach treatment',       'साङ्लो नियन्त्रण',               1500,  4000, 90, array['kitchen','whole house'], 1),
    ('pest_control', 'Termite treatment',         'धमिरा नियन्त्रण',               4000, 15000, 365, array['wood damage','pre-construction'], 2),
    ('pest_control', 'Bed bug treatment',         'उडुस नियन्त्रण',                2500,  6000, 60, array['bedroom','sofa'], 3),
    ('pest_control', 'Rodent control',            'मुसा नियन्त्रण',                 1500,  5000, 60, array['rats','mice'], 4),
    ('pest_control', 'Mosquito fogging',          'लामखुट्टे धुवाँ',                1500,  4000, 15, array['garden','whole house'], 5),
    ('masonry', 'Tile repair / fitting',          'टायल मर्मत / जडान',            2000, 15000, 90, array['cracked tile','new floor','bathroom'], 1),
    ('masonry', 'Wall crack repair',              'भित्ताको चिरा मर्मत',            2000, 10000, 90, array['small cracks','after earthquake'], 2),
    ('masonry', 'Brick & plaster work',           'इँटा र प्लास्टर काम',           3000, 20000, 90, array['new wall','plaster'], 3),
    ('masonry', 'Bathroom renovation',            'बाथरुम मर्मत-सम्भार',          30000,150000, 180, array['full redo','tiles and fittings'], 4),
    ('security', 'CCTV installation',             'सीसीटीभी जडान',               8000, 40000, 180, array['2 cameras','4 cameras','DVR'], 1),
    ('security', 'CCTV repair',                   'सीसीटीभी मर्मत',              1000,  5000, 30, array['no picture','recording stopped'], 2),
    ('security', 'Video doorbell / intercom',     'भिडियो डोरबेल / इन्टरकम',      3000, 12000, 90, array['new install','repair'], 3),
    ('security', 'Smart lock install',            'स्मार्ट लक जडान',              2000,  8000, 90, array['door lock','fingerprint'], 4),
    ('computer', 'Laptop / PC repair',            'ल्यापटप / कम्प्युटर मर्मत',       1000,  8000, 30, array['slow','not starting','screen'], 1),
    ('computer', 'Wi-Fi / router setup',          'वाइफाइ / राउटर सेटअप',           500,  2500, 15, array['weak signal','new router','extender'], 2),
    ('computer', 'Printer repair',                'प्रिन्टर मर्मत',                 800,  4000, 30, array['paper jam','not printing'], 3),
    ('computer', 'Software & virus removal',      'सफ्टवेयर र भाइरस हटाउने',        800,  3000, 15, array['virus','windows install'], 4),
    ('gardening', 'Lawn mowing',                  'घाँस काट्ने',                  1000,  3000,  7, array['small lawn','large lawn'], 1),
    ('gardening', 'Plant care & pruning',         'बिरुवा स्याहार र छाँटकाँट',      1000,  4000,  7, array['pots','trees','hedges'], 2),
    ('gardening', 'Garden setup',                 'बगैँचा तयारी',                5000, 30000, 30, array['new garden','landscaping'], 3),
    ('gardening', 'Rooftop / kitchen garden',     'छत / करेसाबारी',               3000, 15000, 30, array['vegetables','pots','drip watering'], 4)
  ) as s(slug, name, name_ne, min, max, warranty, chips, sort)
  join public.categories c on c.slug = s.slug
  where not exists (select 1 from public.services x where x.category_id = c.id and x.name = s.name);

  -- Named places inside each service area.
  insert into public.localities (district, name, name_ne, area_id)
  select l.district::public.district, l.name, l.name_ne, a.id
  from (values
    ('kathmandu', 'Baneshwor', 'New Baneshwor', 'नयाँ बानेश्वर'),
    ('kathmandu', 'Baneshwor', 'Old Baneshwor', 'पुरानो बानेश्वर'),
    ('kathmandu', 'Baneshwor', 'Shantinagar', 'शान्तिनगर'),
    ('kathmandu', 'Baneshwor', 'Tinkune', 'तीनकुने'),
    ('kathmandu', 'Baneshwor', 'Buddhanagar', 'बुद्धनगर'),
    ('kathmandu', 'Baneshwor', 'Minbhawan', 'मीनभवन'),
    ('kathmandu', 'Baneshwor', 'Battisputali', 'बत्तीसपुतली'),
    ('kathmandu', 'Baneshwor', 'Sinamangal', 'सिनामंगल'),
    ('kathmandu', 'Baneshwor', 'Anamnagar', 'अनामनगर'),
    ('kathmandu', 'Baneshwor', 'Maitighar', 'माइतीघर'),
    ('kathmandu', 'Baneshwor', 'Babarmahal', 'बबरमहल'),
    ('kathmandu', 'Baneshwor', 'Thapathali', 'थापाथली'),
    ('kathmandu', 'Koteshwor', 'Jadibuti', 'जडीबुटी'),
    ('kathmandu', 'Koteshwor', 'Pepsicola', 'पेप्सीकोला'),
    ('kathmandu', 'Koteshwor', 'Mulpani', 'मूलपानी'),
    ('kathmandu', 'Koteshwor', 'Kadaghari', 'कडाघारी'),
    ('kathmandu', 'Koteshwor', 'Gothatar', 'गोठाटार'),
    ('kathmandu', 'Koteshwor', 'Bhimsengola', 'भीमसेनगोला'),
    ('kathmandu', 'Thamel', 'Lazimpat', 'लाजिम्पाट'),
    ('kathmandu', 'Thamel', 'Naxal', 'नक्साल'),
    ('kathmandu', 'Thamel', 'Kamaladi', 'कमलादी'),
    ('kathmandu', 'Thamel', 'Durbar Marg', 'दरबारमार्ग'),
    ('kathmandu', 'Thamel', 'New Road', 'न्युरोड'),
    ('kathmandu', 'Thamel', 'Asan', 'असन'),
    ('kathmandu', 'Thamel', 'Indrachowk', 'इन्द्रचोक'),
    ('kathmandu', 'Thamel', 'Chhetrapati', 'छेत्रपाटी'),
    ('kathmandu', 'Thamel', 'Paknajol', 'पक्नाजोल'),
    ('kathmandu', 'Thamel', 'Sorakhutte', 'सोह्रखुट्टे'),
    ('kathmandu', 'Thamel', 'Bagbazar', 'बागबजार'),
    ('kathmandu', 'Thamel', 'Putalisadak', 'पुतलीसडक'),
    ('kathmandu', 'Thamel', 'Kamalpokhari', 'कमलपोखरी'),
    ('kathmandu', 'Thamel', 'Dillibazar', 'डिल्लीबजार'),
    ('kathmandu', 'Thamel', 'Jamal', 'जमल'),
    ('kathmandu', 'Thamel', 'Tripureshwor', 'त्रिपुरेश्वर'),
    ('kathmandu', 'Thamel', 'Teku', 'टेकु'),
    ('kathmandu', 'Kalanki', 'Kalimati', 'कालीमाटी'),
    ('kathmandu', 'Kalanki', 'Kuleshwor', 'कुलेश्वर'),
    ('kathmandu', 'Kalanki', 'Balkhu', 'बल्खु'),
    ('kathmandu', 'Kalanki', 'Sitapaila', 'सीतापाइला'),
    ('kathmandu', 'Kalanki', 'Swayambhu', 'स्वयम्भू'),
    ('kathmandu', 'Kalanki', 'Chhauni', 'छाउनी'),
    ('kathmandu', 'Kalanki', 'Thankot', 'थानकोट'),
    ('kathmandu', 'Kalanki', 'Naikap', 'नैकाप'),
    ('kathmandu', 'Kalanki', 'Satungal', 'सतुंगल'),
    ('kathmandu', 'Kalanki', 'Dallu', 'डल्लु'),
    ('kathmandu', 'Kalanki', 'Bafal', 'बफल'),
    ('kathmandu', 'Kalanki', 'Ravi Bhawan', 'रविभवन'),
    ('kathmandu', 'Kirtipur', 'Naya Bazar', 'नयाँबजार'),
    ('kathmandu', 'Kirtipur', 'Panga', 'पाँगा'),
    ('kathmandu', 'Kirtipur', 'Chobhar', 'चोभार'),
    ('kathmandu', 'Kirtipur', 'Machhegaun', 'मच्छेगाउँ'),
    ('kathmandu', 'Maharajgunj', 'Basundhara', 'बसुन्धरा'),
    ('kathmandu', 'Maharajgunj', 'Samakhusi', 'सामाखुसी'),
    ('kathmandu', 'Maharajgunj', 'Gongabu', 'गोंगबु'),
    ('kathmandu', 'Maharajgunj', 'Balaju', 'बालाजु'),
    ('kathmandu', 'Maharajgunj', 'Bansbari', 'बाँसबारी'),
    ('kathmandu', 'Maharajgunj', 'Panipokhari', 'पानीपोखरी'),
    ('kathmandu', 'Maharajgunj', 'Baluwatar', 'बालुवाटार'),
    ('kathmandu', 'Maharajgunj', 'Tokha', 'टोखा'),
    ('kathmandu', 'Maharajgunj', 'Dhapasi', 'धापासी'),
    ('kathmandu', 'Maharajgunj', 'Golfutar', 'गोल्फुटार'),
    ('kathmandu', 'Maharajgunj', 'Lainchaur', 'लैनचौर'),
    ('kathmandu', 'Maharajgunj', 'Manamaiju', 'मनमैजु'),
    ('kathmandu', 'Budhanilkantha', 'Chapali', 'चपली'),
    ('kathmandu', 'Budhanilkantha', 'Kapan', 'कपन'),
    ('kathmandu', 'Budhanilkantha', 'Bhangal', 'भंगाल'),
    ('kathmandu', 'Budhanilkantha', 'Narayanthan', 'नारायणथान'),
    ('kathmandu', 'Budhanilkantha', 'Hattigauda', 'हात्तीगौंडा'),
    ('kathmandu', 'Chabahil', 'Boudha', 'बौद्ध'),
    ('kathmandu', 'Chabahil', 'Jorpati', 'जोरपाटी'),
    ('kathmandu', 'Chabahil', 'Gaushala', 'गौशाला'),
    ('kathmandu', 'Chabahil', 'Pashupati', 'पशुपति'),
    ('kathmandu', 'Chabahil', 'Mitrapark', 'मित्रपार्क'),
    ('kathmandu', 'Chabahil', 'Sukedhara', 'सुकेधारा'),
    ('kathmandu', 'Chabahil', 'Dhumbarahi', 'धुम्बाराही'),
    ('kathmandu', 'Chabahil', 'Gokarna', 'गोकर्ण'),
    ('kathmandu', 'Chabahil', 'Mandikatar', 'मण्डिकाटार'),
    ('kathmandu', 'Chabahil', 'Tusal', 'तुसाल'),
    ('kathmandu', 'Chabahil', 'Attarkhel', 'अत्तरखेल'),
    ('lalitpur', 'Satdobato', 'Dhapakhel', 'धापाखेल'),
    ('lalitpur', 'Satdobato', 'Hattiban', 'हात्तीबन'),
    ('lalitpur', 'Satdobato', 'Tikhidewal', 'टिखिदेवल'),
    ('lalitpur', 'Satdobato', 'Sunakothi', 'सुनाकोठी'),
    ('lalitpur', 'Satdobato', 'Harisiddhi', 'हरिसिद्धि'),
    ('lalitpur', 'Satdobato', 'Thecho', 'थेचो'),
    ('lalitpur', 'Satdobato', 'Chapagaun', 'चापागाउँ'),
    ('lalitpur', 'Satdobato', 'Bungamati', 'बुङ्गमती'),
    ('lalitpur', 'Satdobato', 'Khokana', 'खोकना'),
    ('lalitpur', 'Satdobato', 'Godawari', 'गोदावरी'),
    ('lalitpur', 'Imadol', 'Gwarko', 'ग्वार्को'),
    ('lalitpur', 'Imadol', 'Balkumari', 'बालकुमारी'),
    ('lalitpur', 'Imadol', 'Lubhu', 'लुभु'),
    ('lalitpur', 'Imadol', 'Tikathali', 'टीकाथली'),
    ('lalitpur', 'Imadol', 'Lamatar', 'लामाटार'),
    ('lalitpur', 'Imadol', 'Mahalaxmi', 'महालक्ष्मी'),
    ('lalitpur', 'Imadol', 'Sanagaun', 'सानागाउँ'),
    ('lalitpur', 'Imadol', 'Kharibot', 'खरीबोट'),
    ('lalitpur', 'Jawalakhel', 'Lagankhel', 'लगनखेल'),
    ('lalitpur', 'Jawalakhel', 'Ekantakuna', 'एकान्तकुना'),
    ('lalitpur', 'Jawalakhel', 'Kusunti', 'कुसुन्ती'),
    ('lalitpur', 'Jawalakhel', 'Nakhu', 'नखु'),
    ('lalitpur', 'Jawalakhel', 'Nakhipot', 'नख्खिपोट'),
    ('lalitpur', 'Jawalakhel', 'Dhobighat', 'धोबीघाट'),
    ('lalitpur', 'Jawalakhel', 'Bhaisepati', 'भैँसेपाटी'),
    ('lalitpur', 'Jawalakhel', 'Sainbu', 'सैँबु'),
    ('lalitpur', 'Patan', 'Mangal Bazar', 'मंगलबजार'),
    ('lalitpur', 'Patan', 'Gabahal', 'गाबहाल'),
    ('lalitpur', 'Patan', 'Sundhara', 'सुन्धारा'),
    ('lalitpur', 'Patan', 'Kumaripati', 'कुमारीपाटी'),
    ('lalitpur', 'Patan', 'Chyasal', 'च्यासल'),
    ('lalitpur', 'Patan', 'Mahalaxmisthan', 'महालक्ष्मीस्थान'),
    ('lalitpur', 'Pulchowk', 'Kupondole', 'कुपण्डोल'),
    ('lalitpur', 'Pulchowk', 'Thapagaun', 'थापागाउँ'),
    ('lalitpur', 'Pulchowk', 'Shankhamul', 'शंखमूल'),
    ('lalitpur', 'Pulchowk', 'Harihar Bhawan', 'हरिहरभवन'),
    ('lalitpur', 'Pulchowk', 'Jwagal', 'ज्वागल'),
    ('lalitpur', 'Sanepa', 'Jhamsikhel', 'झम्सिखेल'),
    ('lalitpur', 'Sanepa', 'Bakhundol', 'बखुण्डोल'),
    ('bhaktapur', 'Durbar Square', 'Taumadhi', 'तौमढी'),
    ('bhaktapur', 'Durbar Square', 'Dattatreya', 'दत्तात्रेय'),
    ('bhaktapur', 'Durbar Square', 'Byasi', 'ब्यासी'),
    ('bhaktapur', 'Durbar Square', 'Chyamasingh', 'च्यामासिंह'),
    ('bhaktapur', 'Kamalbinayak', 'Changunarayan', 'चाँगुनारायण'),
    ('bhaktapur', 'Kamalbinayak', 'Nagarkot', 'नगरकोट'),
    ('bhaktapur', 'Kamalbinayak', 'Bageshwori', 'बागेश्वरी'),
    ('bhaktapur', 'Madhyapur Thimi', 'Lokanthali', 'लोकन्थली'),
    ('bhaktapur', 'Madhyapur Thimi', 'Sanothimi', 'सानोठिमी'),
    ('bhaktapur', 'Madhyapur Thimi', 'Bode', 'बोडे'),
    ('bhaktapur', 'Madhyapur Thimi', 'Kausaltar', 'कौशलटार'),
    ('bhaktapur', 'Madhyapur Thimi', 'Gatthaghar', 'गट्ठाघर'),
    ('bhaktapur', 'Madhyapur Thimi', 'Nagadesh', 'नगदेश'),
    ('bhaktapur', 'Sallaghari', 'Radhe Radhe', 'राधे राधे'),
    ('bhaktapur', 'Sallaghari', 'Duwakot', 'दुवाकोट'),
    ('bhaktapur', 'Suryabinayak', 'Balkot', 'बालकोट'),
    ('bhaktapur', 'Suryabinayak', 'Jagati', 'जगाती'),
    ('bhaktapur', 'Suryabinayak', 'Sipadol', 'सिपाडोल'),
    ('bhaktapur', 'Suryabinayak', 'Gundu', 'गुण्डु'),
    ('bhaktapur', 'Suryabinayak', 'Katunje', 'कटुन्जे')
  ) as l(district, area, name, name_ne)
  join public.service_areas a on a.district = l.district::public.district and a.name = l.area
  on conflict (district, name) do nothing;

  -- Someone must be able to take every new trade: Fixit Team members cover
  -- them all (the fallback), and independents get trades close to their own.
  insert into public.professional_skills (professional_id, category_id)
  select p.id, c.id
    from public.professionals p
   cross join public.categories c
   where p.pro_type = 'fixit_team'
     and c.slug in ('painting', 'pest_control', 'masonry', 'security', 'computer', 'gardening')
  on conflict do nothing;

  insert into public.professional_skills (professional_id, category_id)
  select k.professional_id, c.id
    from public.professional_skills k
    join public.professionals p on p.id = k.professional_id and p.pro_type = 'independent'
    join public.categories old on old.id = k.category_id
    join (values ('electrical', 'security'), ('electrical', 'computer'), ('carpentry', 'painting'),
                 ('carpentry', 'masonry'), ('plumbing', 'masonry'), ('cleaning', 'pest_control'),
                 ('cleaning', 'gardening')) as m(from_slug, to_slug) on m.from_slug = old.slug
    join public.categories c on c.slug = m.to_slug
  on conflict do nothing;
end;
$$;
revoke execute on function public.seed_catalogue_and_places() from public, anon, authenticated;

select public.seed_catalogue_and_places();

-- --------------------------------------------- 3. area change requests ----
create type public.request_status as enum ('pending', 'approved', 'rejected');

create table public.area_change_requests (
  id              uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (id) on delete cascade,
  area_ids        int[] not null check (cardinality(area_ids) between 1 and 30),
  base_area_id    int not null references public.service_areas (id),
  note            text check (note is null or char_length(note) <= 500),
  status          public.request_status not null default 'pending',
  admin_note      text check (admin_note is null or char_length(admin_note) <= 500),
  decided_by      uuid references public.profiles (id),
  decided_at      timestamptz,
  created_at      timestamptz not null default now()
);
-- One open request per pro; a new one replaces it.
create unique index area_change_requests_one_pending
  on public.area_change_requests (professional_id) where status = 'pending';
alter table public.area_change_requests enable row level security;
create policy "area_change_requests: own read" on public.area_change_requests
  for select to authenticated using (professional_id = auth.uid());
create policy "area_change_requests: admin read" on public.area_change_requests
  for select to authenticated using (public.is_admin());
-- Writes only through the functions below.

-- Approved pros no longer edit their areas directly (pros still being set up
-- can, so onboarding and verification work as before).
drop policy "professional_areas: own" on public.professional_areas;
create policy "professional_areas: own while not approved" on public.professional_areas for all
  using (professional_id = auth.uid() and not public.is_approved_pro(auth.uid()))
  with check (professional_id = auth.uid() and not public.is_approved_pro(auth.uid()));

create or replace function public.guard_pro_base_area()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.base_area_id is distinct from old.base_area_id
     and old.verification_status = 'approved'
     and auth.uid() is not null
     and not public.is_admin() then
    raise exception 'Changing your base area needs admin approval' using errcode = '42501';
  end if;
  return new;
end;
$$;
create trigger professionals_guard_base_area before update of base_area_id on public.professionals
  for each row execute function public.guard_pro_base_area();

create or replace function public.pro_request_area_change(p_area_ids int[], p_base_area int, p_note text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  pro public.professionals;
  areas int[];
  request_id uuid;
  admin_id uuid;
begin
  select * into pro from public.professionals where id = uid;
  if pro.id is null then
    raise exception 'Only professionals can request an area change' using errcode = '42501';
  end if;
  if pro.verification_status <> 'approved' then
    raise exception 'Not verified yet: change your areas in your profile setup' using errcode = '22023';
  end if;
  select array_agg(distinct a.id order by a.id) into areas
    from public.service_areas a where a.id = any (p_area_ids) and a.active;
  if areas is null then
    raise exception 'Pick at least one service area' using errcode = '22023';
  end if;
  if not (p_base_area = any (areas)) then
    raise exception 'Your base area must be one of the areas you pick' using errcode = '22023';
  end if;

  delete from public.area_change_requests where professional_id = uid and status = 'pending';
  insert into public.area_change_requests (professional_id, area_ids, base_area_id, note)
  values (uid, areas, p_base_area, nullif(trim(p_note), ''))
  returning id into request_id;

  for admin_id in select id from public.profiles where role in ('admin', 'super_admin') and status = 'active' loop
    perform public.notify(admin_id, 'area_change_requested', 'Area change request',
                          (select full_name from public.profiles where id = uid) || ' wants to change service areas.',
                          jsonb_build_object('request_id', request_id));
  end loop;
  return request_id;
end;
$$;
revoke execute on function public.pro_request_area_change(int[], int, text) from public, anon;
grant execute on function public.pro_request_area_change(int[], int, text) to authenticated;

create or replace function public.admin_decide_area_change(p_request uuid, p_approve boolean, p_note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  r public.area_change_requests;
begin
  if not public.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  select * into r from public.area_change_requests where id = p_request for update;
  if r.id is null or r.status <> 'pending' then
    raise exception 'This request has already been handled' using errcode = '22023';
  end if;

  if p_approve then
    delete from public.professional_areas where professional_id = r.professional_id;
    insert into public.professional_areas (professional_id, area_id)
    select r.professional_id, unnest(r.area_ids);
    update public.professionals set base_area_id = r.base_area_id where id = r.professional_id;
  end if;

  update public.area_change_requests
     set status = case when p_approve then 'approved'::public.request_status else 'rejected'::public.request_status end,
         admin_note = nullif(trim(p_note), ''),
         decided_by = auth.uid(),
         decided_at = now()
   where id = r.id;

  perform public.notify(
    r.professional_id,
    case when p_approve then 'area_change_approved' else 'area_change_rejected' end,
    case when p_approve then 'Service areas updated' else 'Area change not approved' end,
    case when p_approve then 'Your new service areas are now active.'
         else coalesce('Reason: ' || nullif(trim(p_note), ''), 'Contact Fixit support for details.') end,
    jsonb_build_object('request_id', r.id)
  );
end;
$$;
revoke execute on function public.admin_decide_area_change(uuid, boolean, text) from public, anon;
grant execute on function public.admin_decide_area_change(uuid, boolean, text) to authenticated;

-- Admin list: pending first, with the pro's name and area names.
create or replace function public.admin_area_change_requests()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
      'id', r.id,
      'professional_id', r.professional_id,
      'pro_name', pr.full_name,
      'phone', pr.phone,
      'status', r.status,
      'note', r.note,
      'admin_note', r.admin_note,
      'created_at', r.created_at,
      'decided_at', r.decided_at,
      'new_areas', (select jsonb_agg(a.name order by a.name) from public.service_areas a where a.id = any (r.area_ids)),
      'new_base', (select name from public.service_areas where id = r.base_area_id),
      'current_areas', (select jsonb_agg(a.name order by a.name)
                          from public.professional_areas pa join public.service_areas a on a.id = pa.area_id
                         where pa.professional_id = r.professional_id)
    ) order by (r.status = 'pending') desc, r.created_at desc)
    from public.area_change_requests r
    join public.profiles pr on pr.id = r.professional_id
  ), '[]'::jsonb);
end;
$$;
revoke execute on function public.admin_area_change_requests() from public, anon;
grant execute on function public.admin_area_change_requests() to authenticated;

-- ------------------------------------------- 4. specific services ----------
create table public.professional_services (
  professional_id uuid not null references public.professionals (id) on delete cascade,
  service_id      int not null references public.services (id) on delete cascade,
  created_at      timestamptz not null default now(),
  primary key (professional_id, service_id)
);
create index professional_services_service_idx on public.professional_services (service_id);
alter table public.professional_services enable row level security;
create policy "professional_services: read" on public.professional_services
  for select to authenticated using (true);
create policy "professional_services: own" on public.professional_services for all
  using (professional_id = auth.uid()) with check (professional_id = auth.uid());
create policy "professional_services: admin" on public.professional_services for all
  using (public.is_admin()) with check (public.is_admin());

-- A pro offers a service when they have its trade and either picked no
-- specific services in that trade (= all of them) or picked this one.
create or replace function public.pro_offers_service(p_pro uuid, p_service int)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.services s
      join public.professional_skills k on k.professional_id = p_pro and k.category_id = s.category_id
     where s.id = p_service
       and (
         not exists (select 1
                       from public.professional_services ps
                       join public.services s2 on s2.id = ps.service_id
                      where ps.professional_id = p_pro and s2.category_id = s.category_id)
         or exists (select 1 from public.professional_services ps
                     where ps.professional_id = p_pro and ps.service_id = p_service)
       )
  );
$$;
revoke execute on function public.pro_offers_service(uuid, int) from public, anon;
grant execute on function public.pro_offers_service(uuid, int) to authenticated;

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
    join public.service_areas a on a.id = p_area
    left join public.service_areas ba on ba.id = p.base_area_id
   where p.pro_type = 'independent'
     and p.verification_status = 'approved'
     and public.pro_offers_service(p.id, p_service)
     and exists (select 1 from public.professional_areas pa
                 where pa.professional_id = p.id and pa.area_id = p_area)
     and public.pro_is_free(p.id, p_start, p_end)
   order by 9 nulls last, p.rating_avg desc, p.acceptance_rate desc;
$$;
