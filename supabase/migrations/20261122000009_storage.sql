-- =============================================================================
-- Storage buckets and policies.
-- Path convention: <bucket>/<owner user id>/<file>, so policies can check
-- the first folder against auth.uid().
-- =============================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('avatars',            'avatars',            true,  1048576, array['image/jpeg', 'image/png', 'image/webp']),
  ('product-images',     'product-images',     true,  1048576, array['image/jpeg', 'image/png', 'image/webp']),
  ('verification-docs',  'verification-docs',  false, 5242880, array['image/jpeg', 'image/png', 'application/pdf']),
  ('booking-photos',     'booking-photos',     false, 1048576, array['image/jpeg', 'image/webp']),
  ('record-photos',      'record-photos',      false, 1048576, array['image/jpeg', 'image/webp']),
  ('chat-photos',        'chat-photos',        false, 1048576, array['image/jpeg', 'image/webp'])
on conflict (id) do nothing;

-- Public buckets: anyone reads; owners write their own folder; admins manage
-- product images.
create policy "avatars: owner write" on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "avatars: owner update" on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "product-images: admin" on storage.objects for all to authenticated
  using (bucket_id = 'product-images' and public.is_admin())
  with check (bucket_id = 'product-images' and public.is_admin());

-- Verification documents: private. Owner uploads/reads own; admins read all
-- (the admin console shows them through signed URLs).
create policy "verification-docs: owner" on storage.objects for all to authenticated
  using (bucket_id = 'verification-docs' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'verification-docs' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "verification-docs: admin read" on storage.objects for select to authenticated
  using (bucket_id = 'verification-docs' and public.is_admin());

-- Booking / record / chat photos: path is <uploader id>/<booking id>/<file>.
-- Uploader writes own folder; booking parties (and pros with a pending offer,
-- for booking photos) read via the booking id in the second folder.
create policy "job photos: uploader write" on storage.objects for insert to authenticated
  with check (bucket_id in ('booking-photos', 'record-photos', 'chat-photos')
              and (storage.foldername(name))[1] = auth.uid()::text);
create policy "job photos: parties read" on storage.objects for select to authenticated
  using (bucket_id in ('booking-photos', 'record-photos', 'chat-photos')
         and (
           public.is_admin()
           or public.is_booking_party(((storage.foldername(name))[2])::uuid)
           or (bucket_id = 'booking-photos'
               and public.has_pending_offer(((storage.foldername(name))[2])::uuid))
         ));
