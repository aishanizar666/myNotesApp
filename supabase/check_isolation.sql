-- Use two test accounts, each with one note containing a different image.
-- Replace the five placeholders. Run once with A as viewer, then with B.
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', 'VIEWER_UUID', true);

with samples(account, note_id, image_path) as (
  values
    ('A', 'NOTE_A_UUID'::uuid, 'IMAGE_A_PATH'),
    ('B', 'NOTE_B_UUID'::uuid, 'IMAGE_B_PATH')
)
select auth.uid() as viewer, s.account,
  exists (select 1 from public.courses c where c.id::text = split_part(s.image_path, '/', 2)) as course_visible,
  exists (select 1 from public.notes n where n.id = s.note_id and n.attachment_path = s.image_path) as note_visible,
  exists (select 1 from storage.objects o where o.bucket_id = 'note-images' and o.name = s.image_path) as image_visible
from samples s
order by s.account;
rollback;
