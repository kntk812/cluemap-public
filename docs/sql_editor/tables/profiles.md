## `public.profiles` (context snapshot)

### DDL (current)

```sql
create table public.profiles (
  id uuid not null,
  posts_count integer not null default 0,
  meets_count integer not null default 0,
  followers_count integer not null default 0,
  profile_data jsonb not null default '{}'::jsonb,
  constraint profiles_pkey primary key (id),
  constraint profiles_id_fkey foreign key (id) references public.users(id)
);
```

### RLS / Policies (current)

Policies (p2_*) are defined for this table:

```sql
-- SELECT: anyone
create policy p2_profiles_select_all
on public.profiles
for select
to public
using (true);

-- INSERT: only own row
create policy p2_profiles_insert_own
on public.profiles
for insert
to authenticated
with check (auth.uid() = id);

-- UPDATE: only own row
create policy p2_profiles_update_own
on public.profiles
for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);
```

### Triggers / Functions (current)

- `public.touch_users_profile_updated_at_from_profiles()`\n  - trigger: `trg_profiles_touch_users_profile_updated_at` (AFTER INSERT OR UPDATE ON public.profiles)\n  - effect: updates `public.users.profile_updated_at`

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
  and c.table_name = 'profiles'
order by c.ordinal_position;

-- policies
select *
from pg_policies
where schemaname = 'public'
  and tablename = 'profiles'
order by policyname;

-- triggers
select
  t.tgname,
  pg_get_triggerdef(t.oid) as trigger_def
from pg_trigger t
where t.tgrelid = 'public.profiles'::regclass
  and not t.tgisinternal
order by t.tgname;

-- function definitions (replace proname as needed)
select pg_get_functiondef(p.oid)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('touch_users_profile_updated_at_from_profiles');
```
