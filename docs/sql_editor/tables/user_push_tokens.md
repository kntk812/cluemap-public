## `public.user_push_tokens` (context snapshot)

DDL / RLS の説明は本スナップショットと Supabase 適用履歴を参照（旧 `sql_editor_code/pending/` の `.sql` バンドルは廃止）。Edge Function の参照先は [`tables/README.md`](README.md)。

### DDL (current)

```sql
create table public.user_push_tokens (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  token text not null,
  platform text not null,
  device_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_push_tokens_pkey primary key (id),
  constraint user_push_tokens_user_token_key unique (user_id, token)
);

create index user_push_tokens_user_id_idx on public.user_push_tokens (user_id);
```

### RLS / Policies (current)

```sql
create policy p2_user_push_tokens_select_own
on public.user_push_tokens
for select
to authenticated
using (user_id = auth.uid());

create policy p2_user_push_tokens_insert_own
on public.user_push_tokens
for insert
to authenticated
with check (user_id = auth.uid());

create policy p2_user_push_tokens_update_own
on public.user_push_tokens
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

create policy p2_user_push_tokens_delete_own
on public.user_push_tokens
for delete
to authenticated
using (user_id = auth.uid());
```

### Triggers / Functions (current)

- このバンドルでは `updated_at` 用トリガーは未定義（必要なら他テーブルと同様に追加）

### Read-only introspection

```sql
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'user_push_tokens'
order by c.ordinal_position;

select *
from pg_policies
where schemaname = 'public'
  and tablename = 'user_push_tokens'
order by policyname;
```
