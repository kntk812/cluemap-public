## `public.chat_members` (context snapshot)

DDL / RLS の詳細は本スナップショットと Supabase 側の適用履歴を参照（リポジトリ内の `sql_editor_code/` SQL バンドルは廃止）。

### DDL (current)

```sql
create table public.chat_members (
  conversation_id uuid not null references public.chat_conversations (id) on delete cascade,
  user_id uuid not null references public.users (id) on delete cascade,
  joined_at timestamptz not null default now(),
  role text,
  last_read_at timestamptz,
  constraint chat_members_pkey primary key (conversation_id, user_id)
);

create index chat_members_user_id_idx
  on public.chat_members (user_id);
```

- **`last_read_at`** — When this member last opened the conversation (client updates via `UPDATE` on their row). `NULL` means no explicit read cursor yet; unread aggregation treats it as “before all messages” using `COALESCE(last_read_at, '-infinity')`.

### RLS / Policies (current)

ヘルパー: `public.chat_members_insert_allowed(p_conversation_id uuid, p_user_id uuid)` — DM / group のメンバー追加ルール（bootstrap 含む）。`public.chat_is_member(uuid)` と併用。

```sql
create policy p2_chat_members_select_member
on public.chat_members
for select
to authenticated
using (public.chat_is_member(chat_members.conversation_id));

create policy p2_chat_members_insert
on public.chat_members
for insert
to authenticated
with check (
  public.chat_members_insert_allowed(conversation_id, user_id)
);

create policy p2_chat_members_update_own
on public.chat_members
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy p2_chat_members_delete_own
on public.chat_members
for delete
to authenticated
using (auth.uid() = user_id);
```

### Triggers / Functions (current)

- 専用の `updated_at` トリガーはこのテーブルには無い（会話・メッセージ側を参照）

### RPC (unread counts)

一覧用に **会話 ID の配列を渡し、会話 ID と未読件数の行集合を返す** `public.chat_unread_counts(p_conversation_ids uuid[])`（`SECURITY INVOKER`、`authenticated` に `EXECUTE`）。各会話について、**自分以外が送った** `chat_messages` のうち `created_at > COALESCE(該当メンバー行の last_read_at, '-infinity')` の件数。メンバーでない会話 ID は `0`。

```sql
CREATE OR REPLACE FUNCTION public.chat_unread_counts(
  p_conversation_ids uuid[]
)
RETURNS TABLE (
  conversation_id uuid,
  unread_count bigint
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  SELECT
    x.conv_id AS conversation_id,
    CASE
      WHEN mem.user_id IS NULL THEN 0::bigint
      ELSE (
        SELECT COUNT(*)::bigint
        FROM public.chat_messages m
        WHERE m.conversation_id = x.conv_id
          AND m.sender_id <> auth.uid()
          AND m.created_at > COALESCE(mem.last_read_at, '-infinity'::timestamptz)
      )
    END AS unread_count
  FROM (
    SELECT DISTINCT u.id AS conv_id
    FROM unnest(p_conversation_ids) AS u(id)
  ) AS x
  LEFT JOIN public.chat_members mem
    ON mem.conversation_id = x.conv_id
   AND mem.user_id = auth.uid();
$$;

REVOKE ALL ON FUNCTION public.chat_unread_counts(uuid[]) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.chat_unread_counts(uuid[]) TO authenticated;
```

### Read-only introspection

```sql
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'chat_members'
order by c.ordinal_position;

select *
from pg_policies
where schemaname = 'public'
  and tablename = 'chat_members'
order by policyname;
```
