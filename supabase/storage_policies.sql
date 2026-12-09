-- Supabase Storage setup for Foundly media.
-- Project: sgayfazephwzeiqvqszm
--
-- The bucket stays PRIVATE (public = false). Files are only reachable through
-- the Storage API with a signed URL, and every request is checked by these RLS
-- policies.
--
-- Auth: Firebase (Supabase dashboard -> Authentication -> Third-party auth ->
-- Firebase Auth, project `foundly-mobile`). Firebase ID tokens carry the
-- Firebase UID in the `sub` claim. `firebase-admin-setup/setClaims.js` adds
-- `role: 'authenticated'` to every user, so `auth.uid()` is also available.
--
-- Folder layout written by lib/core/services/supabase_storage_service.dart:
--   {firebaseUid}/{timestamp}_{fileName}

insert into storage.buckets (id, name, public)
values ('foundly-media', 'foundly-media', false)
on conflict (id) do update set public = false;

-- ---------------------------------------------------------------------------
-- READ
-- ---------------------------------------------------------------------------
-- Tag pictures are shown to anonymous finders on the public scan page and
-- community pictures are part of the public feed, so objects must be readable
-- by people who are not the uploader. The bucket is not public: an object is
-- still only reachable through the Storage API and a signed URL, and listing
-- is an app-level concern (the app never lists the bucket).
drop policy if exists "foundly media read" on storage.objects;
create policy "foundly media read"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'foundly-media');

-- ---------------------------------------------------------------------------
-- WRITE / UPDATE / DELETE
-- ---------------------------------------------------------------------------
-- Only inside the uploader's own UID folder. A user can never write, replace
-- or delete somebody else's file.
drop policy if exists "foundly media insert" on storage.objects;
create policy "foundly media insert"
on storage.objects for insert
to anon, authenticated
with check (
  bucket_id = 'foundly-media'
  and (storage.foldername(name))[1] = (auth.jwt() ->> 'sub')
);

drop policy if exists "foundly media update" on storage.objects;
create policy "foundly media update"
on storage.objects for update
to anon, authenticated
using (
  bucket_id = 'foundly-media'
  and (storage.foldername(name))[1] = (auth.jwt() ->> 'sub')
)
with check (
  bucket_id = 'foundly-media'
  and (storage.foldername(name))[1] = (auth.jwt() ->> 'sub')
);

drop policy if exists "foundly media delete" on storage.objects;
create policy "foundly media delete"
on storage.objects for delete
to anon, authenticated
using (
  bucket_id = 'foundly-media'
  and (storage.foldername(name))[1] = (auth.jwt() ->> 'sub')
);
