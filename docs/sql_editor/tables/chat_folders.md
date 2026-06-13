# chat_folders

チャット一覧（Explorer UI）において、ユーザーが作成する「フォルダ」を管理します。
現在は MVP 仕様として、UI上での階層表現はフラット（1階層）を想定していますが、データモデル上は `parent_folder_id` を持ちツリー構造を表現可能です。

## Columns

| Column             | Type        | Default             | Nullable | Description                                              |
| ------------------ | ----------- | ------------------- | -------- | -------------------------------------------------------- |
| `id`               | uuid        | `gen_random_uuid()` | No       | フォルダの主キー                                         |
| `owner_user_id`    | uuid        |                     | No       | このフォルダを所有・閲覧できるユーザーのID (`users` 参照) |
| `parent_folder_id` | uuid        |                     | Yes      | 親フォルダのID (`chat_folders` 参照)                       |
| `name`             | text        |                     | No       | フォルダの表示名                                         |
| `sort_order`       | integer     | `0`                 | No       | 同一階層・同一オーナー内の並び順                         |
| `created_at`       | timestamptz | `now()`             | No       | 作成日時                                                 |
| `updated_at`       | timestamptz | `now()`             | No       | 更新日時（トリガーにより自動更新）                         |

## Constraints & Indexes

- **Primary Key**: `id`
- **Foreign Keys**:
  - `owner_user_id` -> `public.users (id)` ON DELETE CASCADE
  - `parent_folder_id` -> `public.chat_folders (id)` ON DELETE CASCADE
- **Indexes**:
  - `chat_folders_owner_idx` (`owner_user_id`, `sort_order`)
  - `chat_folders_parent_idx` (`parent_folder_id`)

## RLS (Row Level Security)

**Policy Prefix**: `p2_chat_folders_*`

- **SELECT**: `owner_user_id = auth.uid()` の行のみ閲覧可能
- **INSERT**: `owner_user_id = auth.uid()` を指定した行のみ作成可能
- **UPDATE**: `owner_user_id = auth.uid()` の行のみ更新可能（`owner_user_id` の変更は不可）
- **DELETE**: `owner_user_id = auth.uid()` の行のみ削除可能

## Notes

- MVP時点では、アプリUI上からのフォルダ作成や並び替えは実装せず、Supabase Studio等から直接データを挿入して表示確認を行います。
