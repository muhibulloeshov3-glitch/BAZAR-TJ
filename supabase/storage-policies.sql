-- BOZOR TJ: Supabase Storage migration for Firebase-authenticated users
-- Run only AFTER enabling Firebase as a Third-Party Auth provider in Supabase.
-- This makes listing-images publicly readable (marketplace photos/story media),
-- while uploads are restricted to the matching Firebase UID folder.

do $$
declare p record;
begin
  for p in
    select policyname
    from pg_policies
    where schemaname = 'storage'
      and tablename = 'objects'
      and (
        coalesce(qual, '') ilike '%listing-images%'
        or coalesce(with_check, '') ilike '%listing-images%'
      )
  loop
    execute format('drop policy if exists %I on storage.objects', p.policyname);
  end loop;
end $$;

update storage.buckets
set public = true,
    file_size_limit = 20971520,
    allowed_mime_types = array[
      'image/jpeg',
      'image/png',
      'image/webp',
      'image/gif',
      'image/avif',
      'video/mp4',
      'video/webm'
    ]
where id = 'listing-images';

create policy "BOZOR Firebase users upload own media"
on storage.objects
for insert
to anon, authenticated
with check (
  bucket_id = 'listing-images'
  and (select auth.jwt() ->> 'sub') is not null
  and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/bozor-tj-113bd'
  and (select auth.jwt() ->> 'aud') = 'bozor-tj-113bd'
  and (storage.foldername(name))[1] in ('listings', 'stories')
  and (storage.foldername(name))[2] = (select auth.jwt() ->> 'sub')
);

-- Verify bucket settings and the new policy after running this script.
select id, public, file_size_limit, allowed_mime_types
from storage.buckets
where id = 'listing-images';

select policyname, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'storage'
  and tablename = 'objects'
  and (coalesce(qual, '') ilike '%listing-images%'
    or coalesce(with_check, '') ilike '%listing-images%');
