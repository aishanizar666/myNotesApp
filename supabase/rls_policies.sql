-- 2. Run after schema.sql in a new Supabase project.
begin;

grant select, insert, update, delete on public.courses, public.notes
  to authenticated;

-- A student can only read and write their own courses.
create policy courses_owner on public.courses
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Check the course owner for both the existing row and the proposed row.
create policy notes_owner on public.notes
  for all to authenticated
  using (
    exists (
      select 1 from public.courses c
      where c.id = notes.course_id and c.user_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.courses c
      where c.id = notes.course_id and c.user_id = (select auth.uid())
    )
  );

commit;
