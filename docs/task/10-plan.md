# 10 Plan / Calendar（日記 × 出会い）

## 確定した決断ログ（Decision Log）

| 項目 | 決定 | 日付 |
|------|------|------|
| Plan DB方式 | `posts.post_type = 'plan'`（同テーブル管理） | 2026-05-27 |
| Calendar 日付軸 | `post_at` | 2026-05-27 |
| Calendar デフォルト表示 | DAY（縦タイムライン） | 2026-05-27 |
| Plan作成後のDM連携 | 半手動（招待後にユーザーが DM を送る。自動作成なし） | 2026-05-27 |
| account_posts_tab | 自分・他人プロフィールともに残す（削除しない） | 2026-05-27 |
| Account 導線 | Calendar 右上アイコン + DM 一覧ヘッダー右上アイコン | 2026-05-27 |
| Explorer | Coming Soon のまま（タブ残す） | 2026-05-27 |

---

## 未決のまま残っているもの

- DM 内 Plan カードの content JSON スキーマ（実装時に決める）
- 性別・年齢フィルタを設けるか（`relationship_tags` で代替を検討中）
- 繰り返し予定（毎週〇曜）の扱い → MVP 外
- 招待 URL スキームと未ログイン時のフォールバック先
- 公開 Plan の参加承認フロー詳細

---

## このタスクで決めたこと（2026-05 まとめ）

- ボトムナビのカレンダー枠は「Plan ＋ 自分の投稿を日付で見る」画面にする（日記に近い役割）。
- 出会いはマッチング UI ではなく、Plan（遊びの誘い）と DM で起こす。
- Apple 招待状レベルの体験を目指す（日時・場所・誰と・一言）+ アプリ URL での共有。
- 投稿は AI への情報共有が主目的。Calendar 上では「その日何をしたか」の振り返りとして並べる。
- Map 上に全員の Plan を大量表示するのは後回し。まずは自分のカレンダーが主役。
- Account はボトムナビから外す。

参照: docs/cluemap_overview.md, docs/task/12_map-to-sns.md, docs/task/13_update_ui.md, docs/task/05-notifications.md, docs/sql_editor/tables/relationship_tags.md

---

## Phase 0 — DB 設計（確定）

- [x] Plan DB 方式: `posts.post_type = 'plan'` で同テーブル管理（決定 2026-05-27）
- [ ] Plan 用の追加フィールドを決める
  - `posts` 既存: id, user_id, content, post_type, post_at, rated_star, reaction_count, comment_count
  - Plan 専用追加候補: starts_at, ends_at, cover_color, invite_url
  - 追加方法: `posts` に列追加 or JSONB カラム（`meta` 等）で吸収
- [ ] `plan_members` テーブル（参加者・招待状態）
  - plan_post_id(=posts.id), user_id, status(invited/accepted/declined), created_at
  - RLS: 作成者・参加者は閲覧可
- [ ] `relationship_tags` を使った招待候補フィルタ RPC
- [ ] 公開範囲: `posts` の既存構造に合わせて private / invited_only / public を追加
- [ ] Calendar 取得クエリ: `post_type IN ('text','photo','plan')` を `post_at` 降順で取得
- [ ] docs/sql_editor/tables/plan_members.md を追加

---

## Phase 1 — Calendar UI（Flutter）

### 画面仕様（確定）

- デフォルト表示: DAY（縦タイムライン）
- モード切替: DAY ↔ グリッド（ヘッダー内トグル）
- ヘッダー構成（添付モック準拠）
  - 左: ハンバーガー + 月ドロップダウン（"3月 ▾"）
  - 右: 検索アイコン / 追加(+) / 自分アイコン（→ Account）

### 実装チェックリスト

- [ ] 新規 `CalendarPage` を作成（`lib/features/calendar/`）
- [ ] `MainNavigation` index 4 を Account → Calendar に差し替え
  - pages 配列から `accountTab` を削除
  - `CalendarPage()` を追加
- [ ] DAY タイムライン
  - 今日 / 明日 / ... の日付ヘッダー（"Today, Sunday 9"）
  - その日の posts + plan を `post_at` 昇順で縦に並べる
  - Empty 状態: "今日の予定なし / こんな時こそ冒険しませんか。 イベントを作成 +"
- [ ] グリッドモード: 3列、投稿サムネ + Plan カバーを混在
  - Plan と Post の見分け: Plan は左上に小さなバッジ（日時 or "Plan"）
- [ ] 月切替: 前後の矢印または SwipeGesture で月移動
- [ ] ライト / ダーク対応

### 受け入れ条件

- 自分の投稿2件 + Plan1件が DAY に時系列で並ぶ
- DAY ↔ グリッドを切り替えられる
- Calendar 右上アイコンタップで Account へ遷移

---

## Phase 2 — Plan 作成・招待（Apple 招待風）

### 招待フロー（確定: 半手動）

Plan 作成 → 招待ユーザーを選択 → Plan 保存
　→ ユーザーが手動で DM を開く → DM 内で Plan カードを送信 → 相手が承諾 / 辞退

自動的に DM 会話を作成しない。

### 実装チェックリスト

- [ ] Plan 作成シート
  - タイトル（必須）、日時（必須）、場所（Place 選択 or 地図ピン）、カバー色、一言（任意）
  - 招待ユーザー選択（`PageDmAddUsers` の UI を再利用）
  - relationship_tags フィルタで候補絞り込み
- [ ] `plan_members` への UPSERT（作成者は自動で accepted）
- [ ] 招待 URL の発行（MVP: コピー URL のみ。Universal Links は後回し）
  - 形式: `https://cluemap.app/plan/:plan_post_id`（スキームは仮）
- [ ] Plan 詳細画面
  - タイトル / 日時 / 場所 / 参加者一覧 / 承諾・辞退ボタン
  - 「DM でシェア」ボタン → DM スレッドに Plan カードを手動で送れる
- [ ] Plan カード（DM 内）コンポーネント（13_update_ui と統合）
  - 表示: カバー色 + タイトル + 日時 + 参加者アバター
  - タップ → Plan 詳細
- [ ] 招待通知の文案（l10n、日英）— マッチング感を出さない
- [ ] 参加状態管理（invited / accepted / declined）

---

## Phase 3 — 投稿との統合（日記）

- [ ] Calendar クエリ: `posts` を `post_at` で取得（`post_type` フィルタなし → Plan を含む）
- [ ] DAY: Plan と Post を同一リストで `post_at` 昇順ソート
- [ ] 投稿カードタップ → 投稿プレビュー or Place Sheet
- [ ] Plan カードタップ → Plan 詳細
- [ ] グリッド: 投稿サムネ + Plan カバーを混在（Plan は `cover_color` 帯）
- [ ] account_posts_tab は削除しない（自分・他人ともに残す）
  - ただし自分のプロフィールには「Calendar でも見れます」のヒントを追加

---

## Phase 4 — Map / Agent / DM 連携

- [ ] Plan 作成時に place を `places` に ensure
- [ ] 当日の Plan を Map 上で自分用に薄く表示（12_map-to-sns Phase 6 と同期）
- [ ] Agent から Plan 作成（`create_plan_draft` ツール）
  - 「来週土曜デートの店を決めて」→ Agent が候補提示 → Plan 作成シートを下書きで開く
- [ ] Agent: Plan / 過去投稿を contextInfo に渡してプロンプト参照
- [ ] DM: Plan カードを 1:1 / グループに手動で貼れる（Phase 2 の「DM でシェア」ボタン経由）

---

## Phase 5 — 安全・トーン

- [ ] 友達限定 Plan と公開募集 Plan の UI 分離
- [ ] 通報・ブロック導線（既存アカウント設定と接続）
- [ ] NG コピー（マッチング・スコア・スワイプ）を画面文言で確認

---

## Phase 6 — 通知（05-notifications と統合）

- [ ] Plan 招待 / 状態変化のプッシュ通知
- [ ] DM 内 Plan カードへの返信通知（既存 chat 通知に統合）
- [ ] Calendar タブの未読 Plan バッジ

---

## 検証

- [ ] 自分の投稿2件 + Plan1件が Calendar DAY に時系列で並ぶ
- [ ] DAY / グリッドの切替が動く
- [ ] Plan 作成 → DM でシェア → 相手に Plan カードが届く
- [ ] Plan カードタップ → Plan 詳細 → 承諾 / 辞退できる
- [ ] Agent に「来週金曜の夜デート、渋谷で」→ Plan 下書きシートが開く
- [ ] 自分の当日 Plan が Map に薄く出る
- [ ] マッチングアプリに見えないか第三者確認

---

## やらないこと（このタスクでは）

- Plan 作成時に DM 会話を自動作成する
- 全公開の「今夜誰でも来れる」系を MVP で前面に出す
- Map 上に全ユーザーの Plan ピンを常時表示
- 繰り返し予定（毎週〇曜）
- Universal Links（MVP は URL コピーのみ）
- 課金・広告
