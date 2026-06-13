## `public.users` (context snapshot)

### DDL (current)

```sql
create table public.users (
  id uuid not null,
  name text,
  icon text,
  birthdate date,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now(),
  handle text not null unique,
  profile_updated_at timestamp with time zone not null default now(),
  constraint users_pkey primary key (id),
  constraint users_id_fkey foreign key (id) references auth.users(id)
);
```

### RLS / Policies (current)

Policies (p2_*) are defined for this table:

```sql
-- SELECT: anyone
create policy p2_users_select_all
on public.users
for select
to public
using (true);

-- UPDATE: only own row
create policy p2_users_update_own
on public.users
for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);
```

### Triggers / Functions (current)

- `updated_at`: `handle_updated_at()` via trigger `set_profiles_updated_at`（定義はDB側。関数本体は `pg_get_functiondef` で参照）
- `profile_updated_at`: `public.touch_users_profile_updated_at_from_profiles()`（profiles の INSERT/UPDATE を契機）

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
  and c.table_name = 'users'
order by c.ordinal_position;

-- policies
select *
from pg_policies
where schemaname = 'public'
  and tablename = 'users'
order by policyname;

-- triggers
select
  t.tgname,
  pg_get_triggerdef(t.oid) as trigger_def
from pg_trigger t
where t.tgrelid = 'public.users'::regclass
  and not t.tgisinternal
order by t.tgname;

-- function definitions (replace proname as needed)
select pg_get_functiondef(p.oid)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('handle_updated_at');
```
