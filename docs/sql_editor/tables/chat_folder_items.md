# chat_folder_items

`chat_folders` と `chat_conversations` を結びつける中間テーブルです。
1つの会話（DMやグループチャット）を複数のフォルダに所属させることも可能です。

## Columns

| Column            | Type    | Default | Nullable | Description                                         |
| ----------------- | ------- | ------- | -------- | --------------------------------------------------- |
| `folder_id`       | uuid    |         | No       | 属するフォルダのID (`chat_folders` 参照)              |
| `conversation_id` | uuid    |         | No       | 会話のID (`chat_conversations` 参照)                  |
| `sort_order`      | integer | `0`     | No       | 同一フォルダ内での会話の並び順                        |

## Constraints & Indexes

- **Primary Key**: `(folder_id, conversation_id)` （重複登録を防止）
- **Foreign Keys**:
  - `folder_id` -> `public.chat_folders (id)` ON DELETE CASCADE
  - `conversation_id` -> `public.chat_conversations (id)` ON DELETE CASCADE
- **Indexes**:
  - `chat_folder_items_conversation_idx` (`conversation_id`)

## RLS (Row Level Security)

**Policy Prefix**: `p2_chat_folder_items_*`

- **SELECT**: `folder_id` に紐づく `chat_folders` の `owner_user_id` が `auth.uid()` である行のみ閲覧可能
- **INSERT**: `folder_id` の所有者が `auth.uid()` である行のみ追加可能
- **UPDATE**: `folder_id` の所有者が `auth.uid()` である行のみ更新可能
- **DELETE**: `folder_id` の所有者が `auth.uid()` である行のみ削除可能

## Notes

- フォルダ所有者のみが、自身のフォルダに会話を出し入れできる設計です。
- MVP時点では、アプリUI上からのフォルダへの移動操作等は実装せず、Supabase Studio等から直接データを挿入して表示確認を行います。
