## `public.chat_messages` (context snapshot)

DDL / RLS / トリガー / publication の説明は本スナップショットと Supabase 適用履歴を参照（旧 `sql_editor_code/pending/` の `.sql` バンドルは廃止）。

### DDL (current)

```sql
create table public.chat_messages (
  id uuid not null default gen_random_uuid(),
  conversation_id uuid not null references public.chat_conversations (id) on delete cascade,
  channel_id uuid references public.chat_channels (id) on delete cascade,
  parent_message_id uuid references public.chat_messages (id) on delete cascade,
  quote_message_id uuid references public.chat_messages (id) on delete set null,
  sender_id uuid not null references public.users (id),
  content jsonb not null default '{}'::jsonb,
  scheduled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint chat_messages_pkey primary key (id)
);

create index chat_messages_conversation_created_idx
  on public.chat_messages (conversation_id, created_at desc);

create index chat_messages_conversation_channel_created_idx
  on public.chat_messages (conversation_id, channel_id, created_at desc);

create index chat_messages_thread_idx
  on public.chat_messages (conversation_id, parent_message_id, created_at);

create index chat_messages_conversation_quote_idx
  on public.chat_messages (conversation_id, quote_message_id);
```

DM: `channel_id` は `NULL`。グループ: `channel_id` は当該会話の [`chat_channels`](chat_channels.md) を参照（トリガー + RLS で整合）。

最小ペイロード例（列コメント）: `{"type":"text","body":"..."}`。

### RLS / Policies (current)

```sql
create policy p2_chat_messages_select_member
on public.chat_messages
for select
to authenticated
using (public.chat_is_member(chat_messages.conversation_id));

create policy p2_chat_messages_insert_sender_member
on public.chat_messages
for insert
to authenticated
with check (
  sender_id = auth.uid()
  and public.chat_is_member(chat_messages.conversation_id)
  and (
    (
      exists (
        select 1 from public.chat_conversations c
        where c.id = chat_messages.conversation_id and c.kind = 'dm'
      )
      and channel_id is null
    )
    or (
      exists (
        select 1 from public.chat_conversations c
        where c.id = chat_messages.conversation_id and c.kind = 'group'
      )
      and channel_id is not null
      and exists (
        select 1 from public.chat_channels ch
        where ch.id = channel_id and ch.conversation_id = chat_messages.conversation_id
      )
    )
  )
);

create policy p2_chat_messages_update_sender
on public.chat_messages
for update
to authenticated
using (
  sender_id = auth.uid()
  and public.chat_is_member(chat_messages.conversation_id)
)
with check (
  sender_id = auth.uid()
  and public.chat_is_member(chat_messages.conversation_id)
  and (
    (
      exists (
        select 1 from public.chat_conversations c
        where c.id = chat_messages.conversation_id and c.kind = 'dm'
      )
      and channel_id is null
    )
    or (
      exists (
        select 1 from public.chat_conversations c
        where c.id = chat_messages.conversation_id and c.kind = 'group'
      )
      and channel_id is not null
      and exists (
        select 1 from public.chat_channels ch
        where ch.id = channel_id and ch.conversation_id = chat_messages.conversation_id
      )
    )
  )
);

create policy p2_chat_messages_delete_sender
on public.chat_messages
for delete
to authenticated
using (
  sender_id = auth.uid()
  and public.chat_is_member(chat_messages.conversation_id)
);
```

### Triggers / Functions (current)

- `updated_at`: `public.set_updated_at()` — トリガー `trg_chat_messages_set_updated_at`（BEFORE INSERT OR UPDATE）
- DM / グループと `channel_id` の整合: `public.chat_messages_enforce_channel()` — トリガー `trg_chat_messages_enforce_channel`（BEFORE INSERT OR UPDATE OF `conversation_id`, `channel_id`）
- 会話の `last_message_*`: `public.chat_conversations_sync_last_message()` — トリガー `trg_chat_messages_sync_conversation_last`（AFTER INSERT on `chat_messages`）
- 引用整合（同一会話 + 同一チャンネル）: `public.chat_messages_enforce_quote_message()` — トリガー `trg_chat_messages_enforce_quote_message`（BEFORE INSERT OR UPDATE OF `conversation_id`, `channel_id`, `quote_message_id`）

### Realtime (current)

- `ALTER PUBLICATION supabase_realtime ADD TABLE public.chat_messages`（`04_chat_triggers_realtime.sql`）

### Read-only introspection

```sql
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'chat_messages'
order by c.ordinal_position;

select *
from pg_policies
where schemaname = 'public'
  and tablename = 'chat_messages'
order by policyname;

select
  t.tgname,
  pg_get_triggerdef(t.oid) as trigger_def
from pg_trigger t
where t.tgrelid = 'public.chat_messages'::regclass
  and not t.tgisinternal
order by t.tgname;
```

### 適用前ドラフト: `quote_message_id` FK（PGRST200 修正）

**背景:** Flutter は PostgREST 埋め込み `quote_message:quote_message_id(id,sender_id,content)` を使う。`quote_message_id` → `chat_messages.id` の **外部キー** が DB に無いと `PGRST200` となり、一覧取得・送信（insert + returning）が失敗する。

**適用順:** 下記 **1 → 2 → 3**（検証用 0 は任意）。適用後 **4** で PostgREST スキーマを再読込。

```sql
-- =========================================================
-- 0) 事前確認（read-only）
-- =========================================================
select
  c.column_name,
  c.is_nullable
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'chat_messages'
  and c.column_name = 'quote_message_id';

select
  con.conname,
  pg_get_constraintdef(con.oid) as def
from pg_constraint con
where con.conrelid = 'public.chat_messages'::regclass
  and con.contype = 'f'
  and (
    con.conname = 'chat_messages_quote_message_id_fkey'
    or pg_get_constraintdef(con.oid) ilike '%quote_message_id%'
  );

-- =========================================================
-- 1) 列・インデックス（不足時のみ）
-- =========================================================
alter table public.chat_messages
  add column if not exists quote_message_id uuid;

create index if not exists chat_messages_conversation_quote_idx
  on public.chat_messages (conversation_id, quote_message_id);

-- =========================================================
-- 2) 既存データの整合（FK 追加前）
--    存在しない引用先・会話/チャンネル不一致は NULL に落とす
-- =========================================================
update public.chat_messages m
set quote_message_id = null
where m.quote_message_id is not null
  and not exists (
    select 1
    from public.chat_messages q
    where q.id = m.quote_message_id
  );

update public.chat_messages m
set quote_message_id = null
from public.chat_messages q
where m.quote_message_id = q.id
  and (
    m.conversation_id is distinct from q.conversation_id
    or m.channel_id is distinct from q.channel_id
  );

-- =========================================================
-- 3) 外部キー + 引用整合トリガー（ドキュメント DDL 準拠）
-- =========================================================
do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conrelid = 'public.chat_messages'::regclass
      and conname = 'chat_messages_quote_message_id_fkey'
  ) then
    alter table public.chat_messages
      add constraint chat_messages_quote_message_id_fkey
      foreign key (quote_message_id)
      references public.chat_messages (id)
      on delete set null;
  end if;
end $$;

create or replace function public.chat_messages_enforce_quote_message()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  quoted public.chat_messages%rowtype;
begin
  if new.quote_message_id is null then
    return new;
  end if;

  select * into quoted
  from public.chat_messages
  where id = new.quote_message_id;

  if not found then
    raise exception 'quote_message_id % not found', new.quote_message_id;
  end if;

  if quoted.conversation_id is distinct from new.conversation_id then
    raise exception 'quote must be in the same conversation';
  end if;

  if quoted.channel_id is distinct from new.channel_id then
    raise exception 'quote must be in the same channel';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_chat_messages_enforce_quote_message
  on public.chat_messages;

create trigger trg_chat_messages_enforce_quote_message
before insert or update of conversation_id, channel_id, quote_message_id
on public.chat_messages
for each row
execute function public.chat_messages_enforce_quote_message();

-- =========================================================
-- 4) PostgREST スキーマ再読込
--    （Dashboard → Settings → API → Reload schema でも可）
-- =========================================================
notify pgrst, 'reload schema';

-- =========================================================
-- 5) 事後確認（read-only）
-- =========================================================
select pg_get_constraintdef(oid)
from pg_constraint
where conrelid = 'public.chat_messages'::regclass
  and conname = 'chat_messages_quote_message_id_fkey';
```
