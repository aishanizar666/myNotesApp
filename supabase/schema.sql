-- 1. Run once in a new Supabase project. Auth provides auth.users and auth.uid().
begin;

create table public.courses (
  id uuid not null default gen_random_uuid(),
  name text not null,
  user_id uuid not null default auth.uid(),
  code text,
  created_at timestamp without time zone not null default now(),
  instructor text not null default '',
  description text not null default '',
  color bigint not null default 4280391411,
  constraint courses_pkey primary key (id),
  constraint courses_user_id_fkey foreign key (user_id)
    references auth.users(id) on update cascade
);

create table public.notes (
  id uuid not null default gen_random_uuid(),
  course_id uuid not null,
  title text not null,
  content text not null,
  category text not null,
  created_at timestamp with time zone not null default now(),
  event_date date,
  is_bookmarked boolean not null default false,
  attachment_path text,
  constraint notes_pkey primary key (id),
  -- Preserve the original constraint name, including its space.
  constraint "notes_course _id_fkey" foreign key (course_id)
    references public.courses(id) on delete cascade
);

-- Keep both tables private until the owner policies are installed.
alter table public.courses enable row level security;
alter table public.notes enable row level security;
revoke all privileges on public.courses, public.notes
  from public, anon, authenticated, service_role;

commit;
