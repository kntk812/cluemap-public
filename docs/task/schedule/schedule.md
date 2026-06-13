### 📅 スケジュール (最新順)
---

## Week 3 — Map + Agent + DM Plan カード（6/11〜6/17）

### 6/17（水）

- [ ] 3週間の達成状況をメモ → 次スプリントの課題を `docs/task/` に追記

### 6/16（火）

- [ ] 「Plan 作成 → DM でシェア → 相手に Plan カードが届く」を実機確認 — 20分
- [ ] 「Agent に日程を伝えると Plan 下書きシートが開く」を実機確認 — 15分
- [ ] Map に他ユーザーの投稿ピンが出ることを確認 — 15分

### 6/15（月）

- [ ] ユーザーの過去投稿を `contextInfo` に渡す経路を追加 — 25分
- [ ] `create_plan_draft` ツールの骨格実装（入力: title/datetime/area → Plan 作成シートを開く）— 30分

### 6/14（日）— バッファ

### 6/13（土）

- [ ] DM メッセージの content.type='plan' を識別して `PlanCardWidget` を表示 — 30分
- [ ] Plan 詳細から「DM でシェア」ボタン → DM スレッドに Plan カードを手動送信 — 25分

### 6/12（金）

- [ ] `onMapIdle` + debounce で bbox 取得 → RPC 呼び出し — 25分
- [ ] `MapPostThumbnailWidget` を `PointAnnotation.image` に変換するパイプライン（骨格）— 25分

### 6/11（木）

- [ ] Supabase に `rpc_visible_posts` を作成（bbox → score 上位60件）— 35分

---

## Week 2 — Calendar + Plan（6/4〜6/10）

### 6/10（水）

- [ ] 「自分の投稿2件 + Plan1件が DAY に並ぶ」を実機確認 — 15分
- [ ] 残タスクを整理 → Week 3 の優先順位を更新

### 6/9（火）

- [ ] Plan が Calendar DAY タイムラインに出る — 25分
- [ ] Plan カードタップ → Plan 詳細画面（骨格）— 20分

### 6/8（月）

- [ ] Plan 作成シートの骨格 UI（タイトル / 日時 / 場所）— 30分
- [ ] `posts` への UPSERT（`post_type='plan'`）— 20分

### 6/7（日）— バッファ

### 6/6（土）

- [ ] Supabase に `plan_members` テーブルを作成（SQL）— 25分
- [ ] `posts` に Plan 用フィールドを追加（`starts_at`, `ends_at`, `cover_color`）— 20分

### 6/5（金）

- [ ] DAY タイムラインに自分の posts カードを並べる — 25分
- [ ] Empty 状態（"今日の予定なし"）を表示 — 15分

### 6/4（木）

- [ ] `CalendarPage` に DAY タイムラインの骨格 UI を実装 — 30分
- [ ] `posts` を `post_at` 降順で取得する provider/repository 追加 — 20分

---

## Week 1 — DM + ボトムナビ（5/28〜6/3）

### 6/3（水）

- [ ] DM + ナビ + Account の動作を実機で通しチェック — 20分
- [ ] 残タスクを整理 → Week 2 の優先順位を更新

### 6/2（火）

- [ ] プロフィールヘッダーのレイアウトをモックに寄せる — 25分
- [ ] 他人プロフィール時の「DM を始める」ボタン確認 — 15分

### 6/1（月）

- [ ] l10n 漏れ（ダイアログ・スナックバー）を spot check して修正 — 20分
- [ ] チャットバブル・未読表示の見た目調整 — 20分

### 5/31（日）— バッファ

### 5/30（土）

- [ ] DM 一覧ヘッダー右上に自分アイコンを追加 → Account へ push — 25分
- [ ] Calendar 右上ヘッダーアイコン（検索 / 追加 / 自分）の骨格配置 — 20分

### 5/29（金）

- [x] `MainNavigation` pages 配列を新構成（Home / Explorer / Add / DM / Calendar）に変更 — 20分
- [x] `CalendarPage` を空骨格で作成（`lib/features/calendar/calendar_page.dart`） — 20分

### 5/28（木）

- [x] Supabase に DM テストデータを投入（会話2本・メッセージ5件・未読あり） — 30分
- [x] 実機で DM 一覧 → チャット → 既読まで確認 — 20分

---

### ✅ 完了済み / 過去の記録

## Week 0（5/26〜5/27）

- [x] rpc_visible_posts インターフェース → 12_map-to-sns.md Phase 2 に記載
- [x] Plan DB: posts.post_type='plan' 確定 → 10-plan.md Phase 0 に記載
- [x] cluemap_concept.md を新コンセプト（AI / Plan+DM / 地図）に更新
- [x] 10-plan.md / 12_map-to-sns.md / 13_update_ui.md / 05-notifications.md を最新決断に更新
- [x] 方向転換の整合性確認
