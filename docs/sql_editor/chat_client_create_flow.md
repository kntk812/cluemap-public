# Chat: client-side create flow (DM and group)

This documents how the Flutter app creates conversations so it stays aligned with `docs/sql_editor/tables/chat_*.md` snapshots and the Supabase schema applied on the project (`sql_editor_code/` SQL bundles were removed from this repo).

## DM

1. Compute `dm_user_low` and `dm_user_high` as the **ordered pair** of the two user ids so `dm_user_low < dm_user_high` in PostgreSQL **uuid** ordering (the app uses byte-wise comparison of parsed UUIDs to match the DB check constraint).
2. `INSERT` into `chat_conversations` with `kind = 'dm'` and both DM columns set.
3. On **unique violation** (`chat_conversations_dm_users_unique`), `SELECT` the existing row for that pair and reuse its `id` (RLS allows DM participants to read the row before `chat_members` exist).
4. `INSERT` into `chat_members` for **both** users; ignore duplicate-key errors if rows already exist.

Implementation: `ChatConversationsRepository.createOrOpenDm` in `lib/features/chat/chat_conversations_repository.dart`.

## Group

1. `INSERT` into `chat_conversations` with `kind = 'group'` and `dm_user_low` / `dm_user_high` **NULL** (required by `p2_chat_conversations_insert_authenticated` `WITH CHECK`).
2. `INSERT` the creator into `chat_members` **first** so `chat_members_insert_allowed` allows subsequent inserts of other users (empty-group branch only permits the first row when `auth.uid() = p_user_id`).
3. `INSERT` each additional selected user as `chat_members`.
4. Default `chat_channels` row for the group is expected from the trigger in `04_chat_triggers_realtime.sql` (and `07_chat_channels_migration.sql` on older DBs), not from the client.

Implementation: `ChatConversationsRepository.createGroupWithMembers` in `lib/features/chat/chat_conversations_repository.dart`.

## Apply order (reference)

`04_chat_ddl.sql` → `04_chat_rls.sql` → `04_chat_triggers_realtime.sql` (and channel migration files if upgrading an older database).
