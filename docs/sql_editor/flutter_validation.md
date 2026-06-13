## Flutter / Edge validation (note)

このメモは、DBスナップショット（`docs/sql_editor/`）とは別の「動作確認」用です。\nDBの把握が目的の場合は `docs/sql_editor/index.md` と `tables/` を参照してください。

### 1) 参照箇所の確認（Flutter）

現状の Flutter 実装では、プロフィール取得は **`get-profile` Edge Function** 経由です（テーブルを `.from('profiles')` で直接参照していません）。

- `lib/features/auth/auth_provider.dart`
  - `profileProvider` が `functions.invoke('get-profile')` を呼び、結果を `Profile.fromJson(...)` でパースしてキャッシュします
- `lib/features/account/account_page.dart`
  - `profileProvider` の値を表示（タイトルなど）
- `lib/features/account/user/profile.dart`
  - `get-profile` のレスポンス（= id/name/icon/birthdate/created_at/updated_at）を表すモデル

### 2) rename後に壊れやすいポイント

DB rename を入れても Flutter側が壊れない条件は、**`get-profile` が参照するテーブル/SQLが rename後も正しく動き続けること**です。

- `get-profile` が `public.profiles` を直接参照している場合、DB rename 後に 404/500 になり得ます
- `get-profile` が `public.users` を参照するよう更新済み、または view / RPC で吸収しているなら Flutter 側の修正は最小で済みます

### 3) 動作確認手順（Flutter）

1. DBの Phase1-Task B 実行後、アプリを起動（dev flavor でOK）
2. 未ログイン時
   - Welcome へリダイレクトされること（画面遷移が壊れていない）
3. ログイン後（既存ユーザー）
   - `AccountPage` を開く
   - タイトルが `account_loading` → ユーザー名（または `account_title`）に遷移する
4. 端末ログ（debugPrint）を確認
   - `ProfileNotifier: get-profile error:` が出ないこと
5. ログアウト
   - `signOutAndClearCache()` 後に Welcome に戻る
6. アカウント削除（必要ならテストユーザーで）
   - `delete-user` が成功し、ログアウト→Welcome まで完了する

### 4) もし `get-profile` が落ちる場合の切り分け

- Supabase Logs / Edge Function Logs で `get-profile` のエラーを見る
- 典型例:
  - `relation "public.profiles" does not exist` → Edge Function の参照を `public.users` に更新が必要
  - RLS/Policy により SELECT が拒否される → Phase1/2 のRLS方針に合わせて見直しが必要

### 5) 静的解析（Dart）

リリース前や DB/機能変更のたびに、リポジトリルートで次を実行する。

```bash
dart analyze
```

期待: **問題なし**（`No issues found!`）。サンドボックス付きの環境では Flutter のキャッシュ書き込みに失敗することがあるため、その場合は通常のシェルで再実行する。

### 6) Chat / Notifications — 2ユーザー想定の手動検証メモ

前提: `docs/sql_editor/tables/` にあるチャット DDL/RLS/トリガー、および通知（`user_push_tokens` / `mutual_tag_events`）と **相互タグ用トリガー** が Supabase に適用済みであること（旧 `sql_editor_code/pending/` バンドルは廃止。実体は Supabase 適用履歴を正とする）。検証は **SQL Editor** または **2つの `authenticated` セッション**（Dashboard の「Run as user」、またはアプリで別ユーザーでログイン）で行う。

#### 6-1) DM 一意（`dm_user_low` / `dm_user_high` + 部分 UNIQUE）

ユーザー ID を `A`, `B` とし、**UUID の文字列比較で `A < B`** になるように並べる（`dm_user_low` = `LEAST(A,B)`、`dm_user_high` = `GREATEST(A,B)`）。

1. **初回作成**  
   `kind = 'dm'` で `dm_user_low`, `dm_user_high` を上記のソート済みペアで INSERT。続けて `chat_members` に `(conversation_id, A)` と `(conversation_id, B)` を INSERT（RLS/ポリシーに従う）。
2. **重複防止**  
   同じ `(dm_user_low, dm_user_high)` で再度 `chat_conversations` に DM 行を INSERT しようとすると、**部分 UNIQUE インデックス**により **一意制約違反**になることを確認する。
3. **順序チェック**  
   `dm_user_low > dm_user_high` のまま INSERT しようとすると、`CHECK` により **拒否**されることを確認する（アプリ・Edge は常にソート済みペアで書き込む）。

#### 6-2) 相互タグイベント（`relationship_tags` → `mutual_tag_events`）

`relationship_tags` は `(id, target_id, tag)` で「id が target_id に tag を付けた」ことを表す想定。

1. ユーザー `A` が `B` にタグ `t` を付与する行を INSERT（例: `id=A`, `target_id=B`, `tag=t`）。この時点では **まだ相互ではない**ため、トリガーは対向行が無いので **`mutual_tag_events` は増えない**（または増えてもいないことを確認）。
2. 続けてユーザー `B` が `A` に **同じタグ `t`** を付与する行を INSERT（`id=B`, `target_id=A`, `tag=t`）。  
   **2行目の INSERT の AFTER INSERT** で、逆方向の行が存在するため、トリガーが **2件** `mutual_tag_events` に挿入する:  
   `(recipient=A, peer=B, tag=t)` と `(recipient=B, peer=A, tag=t)`。  
   `UNIQUE(recipient_user_id, peer_user_id, tag)` と `ON CONFLICT DO NOTHING` により、**同じ相互成立が重複して積み上がらない**ことを確認する（同じ操作を繰り返しても新規行が増えない）。
3. **RLS**  
   `mutual_tag_events` は **受信者本人のみ SELECT** できるポリシー想定のため、`auth.uid() = A` のセッションでは `recipient_user_id = A` の行だけが見えること、`B` の行は見えないことを確認する（`B` でログインしたセッションでは逆）。

補足: 先に双方向の `relationship_tags` が揃ってからではなく、**後から相互になったとき**にイベントが付くのは **2本目の INSERT がトリガー側**だからである（順序を逆にしても、相互が成立したタイミングの INSERT で同様に 2 行入る）。
