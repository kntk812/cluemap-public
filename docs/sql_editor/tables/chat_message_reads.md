## `public.chat_message_reads` (context snapshot)

DDL / RLS / trigger / publication の説明は本スナップショットと Supabase 適用履歴を参照（旧 `sql_editor_code/pending/` の `.sql` バンドルは廃止）。

### DDL (current)

```sql
create table public.chat_message_reads (
  message_id uuid not null references public.chat_messages (id) on delete cascade,
  user_id uuid not null references public.users (id) on delete cascade,
  read_at timestamptz not null default now(),
  constraint chat_message_reads_pkey primary key (message_id, user_id)
);

create index chat_message_reads_user_read_at_idx
  on public.chat_message_reads (user_id, read_at desc);

create index chat_message_reads_message_read_at_idx
  on public.chat_message_reads (message_id, read_at desc);
```

`message_id + user_id` は一意（同一ユーザーの同一メッセージ既読は1行）。

### RLS / Policies (current)

```sql
create policy p2_chat_message_reads_select_member
on public.chat_message_reads
for select
to authenticated
using (
  exists (
    select 1
    from public.chat_messages m
    where m.id = chat_message_reads.message_id
      and public.chat_is_member(m.conversation_id)
  )
);

create policy p2_chat_message_reads_insert_own
on public.chat_message_reads
for insert
to authenticated
with check (
  user_id = auth.uid()
  and exists (
    select 1
    from public.chat_messages m
    where m.id = chat_message_reads.message_id
      and public.chat_is_member(m.conversation_id)
  )
);

create policy p2_chat_message_reads_update_own
on public.chat_message_reads
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

create policy p2_chat_message_reads_delete_own
on public.chat_message_reads
for delete
to authenticated
using (user_id = auth.uid());
```

### Realtime (current)

- `ALTER PUBLICATION supabase_realtime ADD TABLE public.chat_message_reads`

### Read-only introspection

```sql
select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'chat_message_reads'
order by c.ordinal_position;

select *
from pg_policies
where schemaname = 'public'
  and tablename = 'chat_message_reads'
order by policyname;
```
