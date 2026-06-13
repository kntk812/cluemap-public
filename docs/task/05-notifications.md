# 05 通知ロジック

## このタスクで決めたこと（2026-05 まとめ）

- 通知は「マッチング」「フィード」のための装置にしない。Cluemap の通知は次の3つに絞る。
  1. Plan の招待・更新（10-plan.md）
  2. DM 着信（既存 chat 系）
  3. AI 執事からの想起（"ここどうだった？" など、頻度低・拒否容易）
- プッシュトークンは `public.users` に持たず、`public.user_push_tokens` に分離（端末・OS 複数 / ローテーション / 漏洩切離し）。
- 相互タグの通知は `relationship_tags` のトリガから `mutual_tag_events` にのみ書く。チャット本文はここに載せない。
- チャットの着信判定は `chat_messages` / `chat_conversations` + `chat_members.last_read_at` を正本にする（汎用インボックスへ全件複製しない）。
- 将来「通知センター」を作る場合は、会話単位の薄い投影 / メンションのみ等に限定し、正本は `chat_messages`。
- アカウント系イベントを `user_inbox_events(type, payload)` に寄せる案は別タスク。当面は `mutual_tag_events` で十分。

参照: docs/cluemap_overview.md, docs/task/10-plan.md, docs/task/13_update_ui.md, docs/sql_editor/tables/user_push_tokens.md, docs/sql_editor/tables/mutual_tag_events.md, docs/sql_editor/tables/relationship_tags.md

---

## Supabase（DB / RLS / Realtime）

- [x] `public.user_push_tokens` を作成
- [x] `public.mutual_tag_events` を作成
- [x] RLS: `user_push_tokens` は本人の `user_id` のみ SELECT/INSERT/UPDATE/DELETE
- [x] RLS: `mutual_tag_events` は `recipient_user_id = auth.uid()` のみ SELECT 等
- [x] Realtime: `mutual_tag_events` を publication に追加（受信者にだけ届くよう RLS と組み合わせ）
- [ ] Plan 通知用イベントの設計
  - 案: `plan_invites` の状態変化（invited / accepted / declined）を Realtime で配信
  - 案: 汎用 `user_inbox_events` に寄せる
- [ ] Edge Function: `user_push_tokens` を参照してプッシュ送信（実装: `/cluemap_supabase/supabase/functions`）
- [ ] Edge Function の対象イベント定義
  - DM 着信
  - Plan 招待 / 状態変化
  - 相互タグ成立
  - Agent からの想起（任意・頻度制御）

---

## Flutter（クライアント）

- [ ] 通知許可フロー: iOS の通知許可 + Android 13+ `POST_NOTIFICATIONS` をリクエスト
  - 拒否時の設定誘導モーダル（既存 request_modal パターンに合わせる）
- [ ] デバイストークン取得（FCM / APNs）
- [ ] トークン登録: `public.user_push_tokens` に UPSERT（`user_id + token`、`platform` / `device_id` 保存）
- [ ] トークンローテーション追従
- [ ] ログアウト時クリーンアップ: 現端末のトークン削除 or 失効マーク
- [ ] `notification_manager.dart` を no-op から実装に差し替え
- [ ] フォアグラウンド受信時の挙動（DM はバッジのみ、Plan は SnackBar / シート等）
- [ ] 通知タップでの遷移
  - DM → 該当会話
  - Plan → 該当 Plan 詳細
  - 相互タグ → 相手プロフィール
  - Agent → Agent チャット
- [ ] iOS / Android の通知カテゴリ・サウンド設定

---

## アプリ内通知 / バッジ

- [ ] DM タブの未読バッジ（既存 `chat_unread_counts` 流用）
- [ ] Calendar タブの未読 Plan バッジ
- [ ] Agent ドロワーの新着想起バッジ（任意）

---

## トーン・頻度ルール

- [ ] 1日あたりのプッシュ上限を設計（Plan / DM 以外は最小限）
- [ ] 静かな時間帯（夜間）の Agent 想起停止
- [ ] 「マッチング感」を出さない文面（l10n、日英）
  - NG 例: "あなたに〇〇さんが興味を持っています"
  - OK 例: "〇〇さんから Plan の招待"

---

## SQL 参考（実 DDL は tables/ を正とする）

```sql
-- 端末ごとのプッシュトークン
CREATE TABLE public.user_push_tokens (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  token text NOT NULL,
  platform text NOT NULL,
  device_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT user_push_tokens_pkey PRIMARY KEY (id),
  CONSTRAINT user_push_tokens_user_token_key UNIQUE (user_id, token)
);

CREATE INDEX user_push_tokens_user_id_idx ON public.user_push_tokens (user_id);

-- 相互タグ成立イベント
CREATE TABLE public.mutual_tag_events (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  recipient_user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  peer_user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  tag text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  read_at timestamptz,
  CONSTRAINT mutual_tag_events_pkey PRIMARY KEY (id),
  CONSTRAINT mutual_tag_events_no_self_check CHECK (recipient_user_id <> peer_user_id)
);

CREATE INDEX mutual_tag_events_recipient_created_idx
  ON public.mutual_tag_events (recipient_user_id, created_at DESC);
```

---

## 検証

- [ ] 実機で iOS / Android 両方の許可 → トークン登録 → プッシュ受信
- [ ] ログアウト後に通知が来ない
- [ ] Plan 招待プッシュ → タップ → Plan 詳細
- [ ] DM プッシュ → タップ → 該当会話
- [ ] 夜間の頻度制御

---

## やらないこと（このタスクでは）

- マッチング系の通知（"〇〇さんがあなたを気になっています" 等）
- 開封率を上げるための過剰なプッシュ
- Agent からの高頻度プッシュ（1日 1 通以下を想定）
- 通知センター画面の本格実装（汎用 inbox は別タスク）
