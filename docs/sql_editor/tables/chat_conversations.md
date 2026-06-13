## `public.chat_conversations` (context snapshot)

DDL / RLS / トリガー / publication の説明は本スナップショットと Supabase 適用履歴を参照（旧 `sql_editor_code/pending/` の `.sql` バンドルは廃止）。

### DDL (current)

```sql
create table public.chat_conversations (
  id uuid not null default gen_random_uuid(),
  kind text not null check (kind in ('dm', 'group')),
  name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  dm_user_low uuid references public.users (id) on delete cascade,
  dm_user_high uuid references public.users (id) on delete cascade,
  last_message_at timestamptz,
  last_message_preview text,
  constraint chat_conversations_pkey primary key (id),
  constraint chat_conversations_dm_pair_chk check (
    (
      kind = 'dm'
      and dm_user_low is not null
      and dm_user_high is not null
      and dm_user_low < dm_user_high
    )
    or (
      kind = 'group'
      and dm_user_low is null
      and dm_user_high is null
    )
  )
);

create unique index chat_conversations_dm_users_unique
  on public.chat_conversations (dm_user_low, dm_user_high)
  where kind = 'dm';
```

### RLS / Policies (current)

ヘルパー（`SECURITY DEFINER`）: `public.chat_is_member(uuid)` — メンバー判定（`chat_members` を RLS 再帰回避のため `row_security = off`）。

Policies（`p2_*`）:

```sql
-- SELECT: メンバー、または DM の正規化ペア上のユーザー（bootstrap 可）
create policy p2_chat_conversations_select_member
on public.chat_conversations
for select
to authenticated
using (
  public.chat_is_member(chat_conversations.id)
  or (
    kind = 'dm'
    and (
      auth.uid() = dm_user_low
      or auth.uid() = dm_user_high
    )
  )
);

-- INSERT: DM は作成者がペアの一方、group は dm_* が NULL
create policy p2_chat_conversations_insert_authenticated
on public.chat_conversations
for insert
to authenticated
with check (
  (
    kind = 'dm'
    and dm_user_low is not null
    and dm_user_high is not null
    and (auth.uid() = dm_user_low or auth.uid() = dm_user_high)
  )
  or (
    kind = 'group'
    and dm_user_low is null
    and dm_user_high is null
  )
);

create policy p2_chat_conversations_update_member
on public.chat_conversations
for update
to authenticated
using (public.chat_is_member(chat_conversations.id))
with check (public.chat_is_member(chat_conversations.id));

create policy p2_chat_conversations_delete_member
on public.chat_conversations
for delete
to authenticated
using (public.chat_is_member(chat_conversations.id));
```

### Triggers / Functions (current)

- `updated_at`: `public.set_updated_at()` — トリガー `trg_chat_conversations_set_updated_at`（BEFORE INSERT OR UPDATE）
- `last_message_at` / `last_message_preview`: `public.chat_conversations_sync_last_message()`（`SECURITY DEFINER`）— トリガー `trg_chat_messages_sync_conversation_last` は **`chat_messages` の AFTER INSERT**（メッセージ挿入で会話行を更新）

### Realtime (current)

- `ALTER PUBLICATION supabase_realtime ADD TABLE public.chat_conversations`（`04_chat_triggers_realtime.sql`；既に追加済みならスキップ）

### Read-only introspection

```sql
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'chat_conversations'
order by c.ordinal_position;

select *
from pg_policies
where schemaname = 'public'
  and tablename = 'chat_conversations'
order by policyname;

select
  t.tgname,
  pg_get_triggerdef(t.oid) as trigger_def
from pg_trigger t
where t.tgrelid = 'public.chat_conversations'::regclass
  and not t.tgisinternal
order by t.tgname;
```
