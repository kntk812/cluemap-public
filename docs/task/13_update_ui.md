# 13 UI 更新（DM / Account / Agent / 全体）

## 確定した決断ログ（Decision Log）

| 項目 | 決定 | 日付 |
|------|------|------|
| ボトムナビ構成 | Home / Explorer(CS) / Add(+) / DM / Calendar | 2026-05-27 |
| Explorer | Coming Soon タブとして残す（中身は空のプレースホルダ） | 2026-05-27 |
| Account 導線 | Calendar 右上アイコン + DM 一覧ヘッダー右上アイコン | 2026-05-27 |
| account_posts_tab | 自分・他人プロフィールともに削除しない | 2026-05-27 |
| 他ユーザーへの遷移経路 | 投稿タップ / DM 内アバター / Plan 参加者一覧 → プロフィール | 2026-05-27 |
| 上部バナー | MVP では表示しない | 2026-05-27 |

---

## このタスクで決めたこと（2026-05 まとめ）

- 優先: 既存 DM の仕上げ、Account ページ UI、ナビと画面の役割整理、Agent 強化。
- Calendar（Plan + 投稿の日記）は 10-plan.md。Map は 12_map-to-sns.md。通知は 05-notifications.md。
- コンセプトの重心: 投稿は AI に教える、出会いは Plan + DM、地図は記録。
- SNS 離れ対策として「開かせるフィード」より、自分が使う理由（日記・次の店・友達との Plan）を UI で支える。

---

## ボトムナビ再編（確定）

### 新構成

| index | ラベル | Widget | 備考 |
|-------|--------|--------|------|
| 0 | Home | `HomePage` | 既存 |
| 1 | Explorer | `ExplorerPage`（CS） | Coming Soon タブとして残す |
| 2 | — | Add(+) ボタン | 既存中央 FAB |
| 3 | DM | `DmPage` | 既存 |
| 4 | Calendar | `CalendarPage`（新規） | 10-plan.md |

Account タブは廃止。`MainNavigation` の pages 配列から `AccountPage` を削除。

### 実装チェックリスト

- [ ] `MainNavigation` の pages 配列と `_stackIndexForNav` を上記に更新
- [ ] `CalendarPage`（仮）を index 4 にセット（空画面 → 10-plan で実装）
- [ ] Explorer タブのアイコン・ラベルはそのまま残す。`ExplorerPage` は "Coming Soon" プレースホルダを維持
- [ ] ルーター（`page_router.dart`）の `/account` ルートは維持（他から push で開ける）

---

## DM

### データ・テスト

- [ ] Supabase に DM テストデータを投入（会話・メッセージ・未読）
- [ ] 実機で一覧 → チャット → 既読まで一連確認
- [ ] グループ会話の回帰確認

### UI / UX

- [ ] 一覧ヘッダー右上に自分アイコン（タップで Account へ push）を追加
- [ ] 一覧の空状態・ローディングを Theme 準拠に統一
- [ ] チャットバブル・日付区切り・未読表示の見た目調整
- [ ] 新規 DM / グループ作成（`PageDmAddUsers`）の導線確認
- [ ] Plan カードメッセージ型の追加
  - メッセージ content の type: `plan` を識別して `PlanCardWidget` を表示
  - タップ → Plan 詳細（`/plan/:id`）
- [ ] DM 内ユーザーアバタータップ → 他人プロフィール（`/profile/:userId`）へ push

### 不具合・品質

- [ ] 未読カウントと `chat_members.last_read_at` のズレ確認
- [ ] オフライン時の Isar キャッシュ表示
- [ ] l10n 漏れ（ダイアログ・スナックバー）

---

## Account（プロフィール）

### 導線

- [ ] ボトムナビのタブ廃止（上記ボトムナビ再編で対応）
- [ ] Calendar 右上アイコン → `context.push('/profile/${currentUser.id}')`
- [ ] DM 一覧ヘッダー右上アイコン → 同上
- [ ] 他人プロフィールへの遷移経路を整備
  - 投稿カードのユーザー名 / アバタータップ → `/profile/:userId`
  - DM チャット画面内アバタータップ → `/profile/:userId`
  - Plan 参加者一覧のアバタータップ → `/profile/:userId`

### プロフィール UI

- [ ] プロフィールヘッダー（アイコン・名前・bio）のレイアウトをモックに寄せる
- [ ] account_posts_tab は自分・他人プロフィールともに残す（削除しない）
  - 自分のプロフィールには「投稿は Calendar でも見れます →」のヒントを添える
- [ ] 投稿削除フロー UI（Edge Function 連携後の確認ダイアログ・スナックバー）
- [ ] 他人プロフィール時の「DM を始める」ボタン
- [ ] `relationship_tags` のタグ表示・タグ付け UI（マッチング感を出さないトーン）
- [ ] 不要なタブがあれば非表示

### 設定

- [ ] `page_account_settings` の項目整理・見た目
- [ ] ログアウト・言語・通知（05 と接続）の配置
- [ ] プッシュ通知許可フローへの入口（05-notifications.md 参照）

---

## Agent 機能の向上

### プロダクト

- [ ] Agent の役割文案: 「街の執事」「過去に行った店を覚えている」を UI で1行表示
- [ ] 投稿 → AI メモリのループを説明するオンボーディング or ヒント（1画面で可）
- [ ] Plan 作成導線（自然言語 → Plan 下書き）を UI で示す

### 実装

- [ ] ユーザーの過去投稿・place 情報を `contextInfo` に渡す経路を整理
- [ ] `search_place` / `get_weather` 結果を Place Sheet へ繋ぐ導線の明確化
- [ ] 新ツール `create_plan_draft` を追加（10-plan.md Phase 4 と統合）
  - 入力: title, datetime, area または place, participants（任意）
  - 出力: Plan 作成シートを下書きで開く
- [ ] チャットタイトル自動生成の品質確認
- [ ] エラー時メッセージの l10n 化

### やらない（Agent）

- 課金プラン（Free/Light/Standard/Pro）の実装
- Agent から Route シートを開く function calling
- Agent からの完全自動 Plan 確定（下書き止まり）

---

## 全体 UI（横断）

- [ ] ボトムナビラベルと実画面の一致確認（Home / Explorer / Add / DM / Calendar）
- [ ] テーマ色・TextTheme の直書きが残っていないか主要画面を spot check
- [ ] Material Symbols の統一（`Icons.*` 残存の `Symbols.*` への置換）
- [ ] ローディング表示（CircularProgressIndicator）の色を Theme 準拠に
- [ ] 共通のシート chrome（角丸・shadow）が複数箇所で重複していないか確認
- [ ] 上部バナー（相性の良い人）は表示しない。該当 UI の枠がある場合は削除

---

## ドキュメント

- [ ] docs/cluemap_concept.md を新コンセプト（AI / Plan / DM / 地図＝発見・記録）に更新
- [ ] docs/cluemap_overview.md の Plan・Map 節と本タスクの TODO を同期

---

## 推奨実装順（2〜3週間想定）

1. DM テストデータ投入 + 実機確認（13）
2. ボトムナビ再編（pages 配列 + CalendarPage 空骨格）（13 + 10）
3. DM ヘッダー右上に自分アイコン追加 → Account 遷移（13）
4. Calendar DAY 骨格 + posts 取得クエリ（10）
5. Plan 作成シート MVP（10）
6. Map シャドウレイヤー + rpc_visible_posts 骨格（12）
7. Agent context に過去投稿を載せる（13）
8. Agent `create_plan_draft` ツール（13 + 10）
9. Account UI 仕上げ（13）

---

## 3週間ルール

方向転換（2026-05）から最低3週間は、上記領域以外の大きな新機能（Wiki、課金、プッシュ本番化、Explorer 本実装）を着手しない。
