## `public.chat_channels` (context snapshot)

Group conversations only: each row is a channel inside a `chat_conversations` row (`kind = 'group'`). DMs do not use this table; `chat_messages.channel_id` stays `NULL` for DM.

DDL / RLS / トリガー / publication の説明は本スナップショットと Supabase 適用履歴を参照（旧 `sql_editor_code/pending/` の `.sql` バンドルは廃止）。既存 DB 向けのチャンネル追加分も同様。

### DDL (current)

```sql
create table public.chat_channels (
  id uuid not null default gen_random_uuid(),
  conversation_id uuid not null references public.chat_conversations (id) on delete cascade,
  name text not null,
  is_default boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint chat_channels_pkey primary key (id)
);

create unique index chat_channels_conversation_default_unique
  on public.chat_channels (conversation_id)
  where is_default;

create index chat_channels_conversation_sort_idx
  on public.chat_channels (conversation_id, sort_order);
```

### RLS / Policies (current)

- `p2_chat_channels_select_member` — SELECT: `chat_is_member(conversation_id)`
- `p2_chat_channels_insert_member` / `update_member` / `delete_member` — mutating: member (MVP)

### Triggers / Functions (current)

- `updated_at`: `public.set_updated_at()` — `trg_chat_channels_set_updated_at`
- New `kind = 'group'` conversation: `public.chat_conversations_create_default_channel()` — AFTER INSERT on `chat_conversations` (default row `name = 'general'`)

### Realtime (current)

- `ALTER PUBLICATION supabase_realtime ADD TABLE public.chat_channels`（`04_chat_triggers_realtime.sql` / `07_chat_channels_migration.sql`）

### Read-only introspection

```sql
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'chat_channels'
order by c.ordinal_position;

select *
from pg_policies
where schemaname = 'public'
  and tablename = 'chat_channels'
order by policyname;
```
