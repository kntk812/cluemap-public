## `public.relationship_tags` (context snapshot)

### DDL (current)

```sql
create table public.relationship_tags (
  id uuid not null,
  target_id uuid not null,
  tag text not null,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now(),
  constraint relationship_tags_pkey primary key (id, target_id, tag),
  constraint relationship_tags_id_fkey foreign key (id) references public.users(id),
  constraint relationship_tags_target_id_fkey foreign key (target_id) references public.users(id),
  constraint relationship_tags_no_self_check check (id <> target_id)
);
```

### RLS / Policies (current)

Policies (p2_*) are defined for this table:

```sql
-- SELECT: anyone
create policy p2_relationship_tags_select_all
on public.relationship_tags
for select
to public
using (true);

-- INSERT/UPDATE/DELETE: only rows where id = auth.uid()
create policy p2_relationship_tags_insert_own
on public.relationship_tags
for insert
to authenticated
with check (auth.uid() = id);

create policy p2_relationship_tags_update_own
on public.relationship_tags
for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

create policy p2_relationship_tags_delete_own
on public.relationship_tags
for delete
to authenticated
using (auth.uid() = id);
```

### Triggers / Functions (current)

- `updated_at`: `public.set_relationship_tags_updated_at()`\n  - trigger: `trg_set_relationship_tags_updated_at` (BEFORE INSERT OR UPDATE)

### Read-only introspection

```sql
-- columns
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'relationship_tags'
order by c.ordinal_position;

-- policies
select *
from pg_policies
where schemaname = 'public'
  and tablename = 'relationship_tags'
order by policyname;

-- triggers
select
  t.tgname,
  pg_get_triggerdef(t.oid) as trigger_def
from pg_trigger t
where t.tgrelid = 'public.relationship_tags'::regclass
  and not t.tgisinternal
order by t.tgname;

-- function definitions
select pg_get_functiondef(p.oid)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('set_relationship_tags_updated_at');
```
