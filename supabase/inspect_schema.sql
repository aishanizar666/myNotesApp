-- Run in Supabase SQL Editor and export the result as CSV.
-- Read-only metadata. No user records, note contents or image files.
with app_tables as (
  select c.oid, c.relname, c.relrowsecurity, c.relforcerowsecurity
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relname in ('courses', 'notes')
    and c.relkind in ('r', 'p')
)
select 'table' as section, t.relname::text as object_name,
  jsonb_build_object('rls', t.relrowsecurity, 'force_rls', t.relforcerowsecurity) as definition
from app_tables t
union all
select 'column', t.relname::text,
  jsonb_build_object('position', a.attnum, 'name', a.attname,
    'type', format_type(a.atttypid, a.atttypmod), 'not_null', a.attnotnull,
    'default', pg_get_expr(d.adbin, d.adrelid),
    'identity', a.attidentity, 'generated', a.attgenerated)
from app_tables t
join pg_attribute a on a.attrelid = t.oid
left join pg_attrdef d on d.adrelid = t.oid and d.adnum = a.attnum
where a.attnum > 0 and not a.attisdropped
union all
select 'constraint', t.relname::text,
  jsonb_build_object('name', k.conname, 'sql', pg_get_constraintdef(k.oid))
from app_tables t join pg_constraint k on k.conrelid = t.oid
union all
select 'index', t.relname::text, jsonb_build_object('sql', pg_get_indexdef(i.indexrelid))
from app_tables t join pg_index i on i.indrelid = t.oid
where not exists (select 1 from pg_constraint k
  where k.conindid = i.indexrelid and k.conrelid = t.oid)
union all
select 'trigger', t.relname::text, jsonb_build_object('sql', pg_get_triggerdef(g.oid))
from app_tables t join pg_trigger g on g.tgrelid = t.oid
where not g.tgisinternal
union all
select 'policy', p.schemaname || '.' || p.tablename,
  jsonb_build_object('name', p.policyname, 'mode', p.permissive,
    'roles', p.roles, 'command', p.cmd, 'using', p.qual, 'with_check', p.with_check)
from pg_policies p
where (p.schemaname = 'public' and p.tablename in ('courses','notes'))
   or (p.schemaname = 'storage' and p.tablename = 'objects')
union all
select 'grant', g.table_name::text,
  jsonb_build_object('role', g.grantee, 'privilege', g.privilege_type, 'grantable', g.is_grantable)
from information_schema.table_privileges g
where g.table_schema = 'public' and g.table_name in ('courses','notes')
  and g.grantee in ('anon', 'authenticated', 'service_role', 'PUBLIC')
union all
select 'bucket', b.id::text,
  jsonb_build_object('public', b.public, 'size', b.file_size_limit, 'types', b.allowed_mime_types)
from storage.buckets b where b.id = 'note-images'
order by 1, 2, 3;
