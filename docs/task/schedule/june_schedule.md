# 6月 週間スケジュール

---

## Week 2 後半（6/8 〜 6/12）— Calendar 仕上げ + Plan DB

目標: DAY タイムラインを動かし、Plan を DB に保存・作成シートから登録できる

### 6/8（月）

- DAY タイムラインに自分の posts カードを並べる（6/5 より繰越）
- Empty 状態（今日の予定なし）を表示（6/5 より繰越）
- Supabase に plan_members テーブルを作成・SQL（6/6 より繰越）

### 6/9（火）

- posts に Plan 用フィールドを追加（starts_at, ends_at, cover_color）（6/6 より繰越）
- Plan 作成シートの骨格 UI（タイトル / 日時 / 場所）
- posts への UPSERT（post_type='plan'）

### 6/10（水）

- Plan が Calendar DAY タイムラインに出る
- Plan カードタップ → Plan 詳細画面（骨格）

### 6/11（木）

- 自分の投稿2件 + Plan1件が DAY に並ぶことを実機確認
- 残タスク整理 → Week 3 の優先順位を確認

### 6/12（金）— バッファ

---

## Week 3（6/13 〜 6/17）— Plan × DM 連携

目標: DM で Plan カードを送れる

### 6/13（土）

- DM メッセージの content.type='plan' を識別して PlanCardWidget を表示
- Plan 詳細から「DM でシェア」ボタン → DM スレッドに Plan カードを手動送信

### 6/14（日）— バッファ

### 6/15（月）

- ユーザーの過去投稿を contextInfo に渡す経路を追加
- create_plan_draft ツールの骨格実装

### 6/16（火）

- Plan 作成 → DM でシェア → 相手に Plan カードが届くを実機確認
- Agent に日程を伝えると Plan 下書きシートが開くを実機確認

### 6/17（水）

- 3週間の達成状況をメモ
- 7月タスクを作成（Map 投稿ピン は戦略確定後に内容を決める）

---

## ✅ 完了済み

### 6/4（木）
- CalendarPage に DAY タイムラインの骨格 UI を実装
- posts を post_at 降順で取得する provider / repository を追加

### 6/2（火）
- DM 一覧ヘッダー右上に自分アイコン追加（タップで Account へ push）
- プロフィールヘッダーのレイアウト調整
- chat の UI 修正
- chat で icon 表示

### 6/1（月）
- DM チャットバブルの「99」バグ修正（引用ボタンアイコン）
- チャットバブルの見た目調整（余白・フォントサイズ）

### 5/30（土）
- ボトムナビ再編: MainNavigation の pages 配列を Home / Explorer / Add / DM / Calendar に変更
- CalendarPage を空骨格で作成（lib/features/calendar/calendar_page.dart）

- 2026-05-29: DM 送受信（chat_message_reads テーブル作成・FK 修正）
- 2026-05-27: 長期方針確定（Calendar 先行 / Map 後 / 通知は Phase 3）

---

## UI バックログ（6/3 発見・優先度低・時間があるとき）

- ロゴを修正したい C.M. → CM
- Chat の削除機能がない
- DM の入力欄（input_area）を agent と同じ UI にする
- BottomNavibar / Appbar のアイコン weight・Grade・Optical Size を Figma で検証して修正
- chat 検索の UI 修正
- Chat 選択などでバイブレーションを入れたい
- デフォルトの Account icon を修正したい
- /create-post を下からスライドさせたい

---

## 保留（戦略確定後に判断）

- Supabase に rpc_visible_posts を作成（bbox → スコア上位60件）
- onMapIdle + debounce で bbox 取得 → RPC 呼び出し
  → Map に「プレゼンス・Plan募集」の仕事を与えるか確定してから着手
