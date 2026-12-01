-- Product images for the seeded store products: flat illustrations drawn in
-- supabase/product-images (draw.py), uploaded to the product-images bucket
-- under seed/<slug>.png by supabase/product-images/upload.sh.
--
-- Runs here (hosted databases are already seeded) and again at the end of
-- seed.sql (on a local reset the seed runs after the migrations). Products
-- that already have a photo (e.g. uploaded in the admin console) keep it.

create or replace function public.seed_product_images()
returns void
language sql
set search_path = ''
as $$
  update public.products p
     set image_path = 'seed/' || m.slug || '.png'
    from (values
      ('Chrome bib tap (½")',                    'chrome-bib-tap'),
      ('PVC pipe fittings set (pack of 10)',     'pvc-pipe-fittings-set'),
      ('Teflon thread seal tape (pack of 3)',    'teflon-thread-seal-tape'),
      ('Flexible connection pipe 18"',           'flexible-connection-pipe-18'),
      ('Angle valve (½")',                       'angle-valve'),
      ('Waterproof silicone sealant 280 ml',     'waterproof-silicone-sealant-280-ml'),
      ('2.5 mm copper wire (10 m)',              '2-5-mm-copper-wire-10-m'),
      ('Modular switch 6A (pack of 5)',          'modular-switch-6a'),
      ('5-pin 16A socket',                       '5-pin-16a-socket'),
      ('LED bulb 12W (pack of 4)',               'led-bulb-12w'),
      ('MCB 32A double pole',                    'mcb-32a-double-pole'),
      ('Bathroom cleaner 1 L',                   'bathroom-cleaner-1-l'),
      ('Floor cleaner concentrate 2 L',          'floor-cleaner-concentrate-2-l'),
      ('Microfibre cloths (pack of 6)',          'microfibre-cloths-pack-of-6'),
      ('Drain cleaner granules 500 g',           'drain-cleaner-granules-500-g'),
      ('Water tank cleaning kit',                'water-tank-cleaning-kit'),
      ('Adjustable wrench 10"',                  'adjustable-wrench-10'),
      ('Screwdriver set (12-in-1)',              'screwdriver-set-12-in-1'),
      ('Voltage tester pen',                     'voltage-tester-pen'),
      ('Plunger with long handle',               'plunger-with-long-handle')
    ) as m(name, slug)
   where p.name = m.name and p.image_path is null;
$$;
revoke execute on function public.seed_product_images() from public, anon, authenticated;

select public.seed_product_images();
