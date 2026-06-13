## `public.mutual_tag_events` (context snapshot)

DDL / RLS の説明は本スナップショットと Supabase 適用履歴を参照（旧 `sql_editor_code/pending/` の `.sql` バンドルは廃止）。相互タグ行の挿入は [`relationship_tags`](relationship_tags.md) への AFTER INSERT トリガー。クライアントからの INSERT ポリシーは無い（`SECURITY DEFINER` 関数が RLS をバイパスして挿入）。

### DDL (current)

```sql
create table public.mutual_tag_events (
  id uuid not null default gen_random_uuid(),
  recipient_user_id uuid not null references public.users (id) on delete cascade,
  peer_user_id uuid not null references public.users (id) on delete cascade,
  tag text not null,
  created_at timestamptz not null default now(),
  read_at timestamptz,
  constraint mutual_tag_events_pkey primary key (id),
  constraint mutual_tag_events_no_self_check check (recipient_user_id <> peer_user_id),
  constraint mutual_tag_events_recipient_peer_tag_uniq unique (recipient_user_id, peer_user_id, tag)
);

create index mutual_tag_events_recipient_created_idx
  on public.mutual_tag_events (recipient_user_id, created_at desc);
```

### RLS / Policies (current)

```sql
create policy p2_mutual_tag_events_select_recipient
on public.mutual_tag_events
for select
to authenticated
using (recipient_user_id = auth.uid());

create policy p2_mutual_tag_events_update_recipient
on public.mutual_tag_events
for update
to authenticated
using (recipient_user_id = auth.uid())
with check (recipient_user_id = auth.uid());

create policy p2_mutual_tag_events_delete_recipient
on public.mutual_tag_events
for delete
to authenticated
using (recipient_user_id = auth.uid());
```

### Triggers / Functions (current)

- **挿入元**: `public.mutual_tag_events_on_relationship_tags_insert()`（`SECURITY DEFINER`）— トリガー `trg_relationship_tags_mutual_tag_events`（`relationship_tags` の AFTER INSERT）。逆方向のタグ行が存在するとき、受信者ごとに 2 行を `ON CONFLICT DO NOTHING` で投入（`UNIQUE (recipient_user_id, peer_user_id, tag)`）。

### Realtime (optional)

- バンドルコメント例: `ALTER PUBLICATION supabase_realtime ADD TABLE ONLY public.mutual_tag_events;`

### Read-only introspection

```sql
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'mutual_tag_events'
order by c.ordinal_position;

select *
from pg_policies
where schemaname = 'public'
  and tablename = 'mutual_tag_events'
order by policyname;

select pg_get_functiondef(p.oid)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname = 'mutual_tag_events_on_relationship_tags_insert';
```
