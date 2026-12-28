begin;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('note-images', 'note-images', false, 5242880,
  array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

do $$
begin
  if exists (select 1 from storage.buckets where id = 'note-images' and public) then
    raise exception 'The existing note-images bucket must be private';
  end if;
end;
$$;

-- Every new image gets a unique path: user ID / course ID / file.
drop policy if exists notebook_images_insert on storage.objects;
create policy notebook_images_insert on storage.objects
for insert to authenticated
with check (
  bucket_id = 'note-images'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (
    select 1 from public.courses c
    where c.id::text = (storage.foldername(storage.objects.name))[2]
      and c.user_id = (select auth.uid())
  )
);

drop policy if exists notebook_images_select on storage.objects;
create policy notebook_images_select on storage.objects
for select to authenticated
using (
  bucket_id = 'note-images'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists notebook_images_delete on storage.objects;
create policy notebook_images_delete on storage.objects
for delete to authenticated
using (
  bucket_id = 'note-images'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

commit;
