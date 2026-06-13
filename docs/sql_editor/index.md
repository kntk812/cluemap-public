## Supabase DB index (context)

このフォルダは **AI/人間が Supabase の現状（table / RLS / policy / trigger / function）を把握するためのスナップショット**です。  
マイグレーション用の **バンドル SQL ファイル** は `docs/sql_editor` 直下には置きません（チームの `supabase/migrations/` 等へ）。スキーマの説明と、適用前ドラフトを含めた参照用 SQL は [`tables/`](tables/)（運用は [`tables/README.md`](tables/README.md)）に集約し、**実 DB への適用済み DDL は Supabase 側の履歴またはチームの migrations を正とする**（本リポジトリの `docs/sql_editor/sql_editor_code/` は廃止）。

### Table-based docs (recommended)

- Profile system
  - `tables/users.md`
  - `tables/profiles.md`
  - `tables/relationship_tags.md`
- Posts / Places
  - `tables/posts.md`
  - `tables/post_images.md`
  - `tables/post_places.md`
  - `tables/places.md`
  - `tables/place_infos.md`
  - `tables/place_monthly_posts.md`
  - `tables/spatial_ref_sys.md`
- Chat（04）
  - `tables/chat_conversations.md`
  - `tables/chat_members.md`（未読: `last_read_at` + `chat_unread_counts` の定義を本文に記載）
  - `tables/chat_channels.md`（グループ用チャンネル; 追加分はスナップショット＋ Supabase 適用履歴）
  - `tables/chat_messages.md`
  - `tables/chat_message_reads.md`
  - `tables/chat_folders.md`（追加分はスナップショット＋ Supabase 適用履歴）
  - `tables/chat_folder_items.md`（同上）
- Notifications（05）
  - `tables/user_push_tokens.md`
  - `tables/mutual_tag_events.md`

### Notes

- [`extensions.md`](extensions.md)
- ドラフト SQL の扱い: [`tables/README.md`](tables/README.md)
- 必要な情報は `tables/` とルートの補助ドキュメントに集約する

### Root snapshot

- （削除済み）`docs/sql_editor.md` — 以前は「単一ファイルの全体スナップショット」だったが、情報が重複しやすいため table 単位へ移行した
