# 06 Agent 機能

参照: `docs/agent_idea.md`、パイプライン計画（`agent_pipeline_implementation` / Phase 2 完了分）、`docs/file_system.md`（agent 配下の責務）。

---

## 現状（Phase 2 まで）

- **パイプライン**: Input Analyzer（`geminiAnalyzeInput` + `responseSchema`）→ Tool Executor（`search_place`, `get_weather` 等）→ Response Composer（`toolResultsContext` + ストリーム）→ UI。
- **マップ**: `agentPlacesToShowProvider` で `search_place` 先頭 1 件のピン（複数ピンは未対応）。
- **未接続**: `chat.summary` は多くの経路で未設定。`memory_update` の永続化・Post Process は Phase 4 想定。

---

## 1. Text 生成・クオリティ改善（Phase 3 パーソナライズの前）

**方針**: 各タスクは 1 ファイル or 明確な 1 責務。完了時は `dart analyze` と Agent シート送信のスモークテスト。

### A. システム（プロンプト・生成パイプライン）

- [x] `generate_by_gemini.dart` / `AgentResponseComposer`: 最終回答用の**システム指示**を追加（Markdown で見出し・箇条書き、住所・店名を明示、長さの目安など）。既存の `geminiGenerateContentStream` 呼び出しは壊さない。
- [ ] **Analyzer**（`geminiAnalyzeInput`）: 複合意図（場所 + 天気など）で `tool_calls` が欠けないよう、システムプロンプトを必要なら補強（現状は responseSchema 中心）。
- [x] ツール結果があるとき: `_formatToolResults` を**人間可読な要約**にするか、Composer 用プロンプトで「ツール結果を踏まえて」と明示（JSON のみ長文投入を避ける／併記するなら短い要約 + 補足）。
- [x] `send_handler` / `AgentChatCoordinator`: **生成失敗時**にユーザーへ分かる短文を `AgentMessage.response` に入れる（`AppLocalizations` キーは最小限）。
- [x] **ストリーミング例外**: ネットワーク・API キー・空応答など、失敗パスの一貫性（ログは `kDebugMode` に限定するか方針を決める）。
- [x] **画像付きメッセージ**: マルチモーダル時の Composer / Analyzer の挙動を確認し、ギャップがあればタスク化。（特にギャップなし確認済み）

### B. UI（表示・Markdown）

- [x] `component/chat_agent_content/chat_bubble.dart` の `MarkdownBody`: `MarkdownStyleSheet` を `Theme.of(context)` と `light_theme` / `dark_theme` に揃え、ハードコード色を避ける（プロジェクトルール `cluemap.mdc`）。
- [x] **リンク**: `url_launcher` 等で外部ブラウザ起動、必要なら `launchMode` を指定。
- [ ] **コードブロック**: 表示崩れ・横スクロールの有無を確認。
- [x] **ストリーミング中の Markdown**: 途中でリストや強調が壊れて見える場合の許容方針（バッファは重いので、原則ドキュメントに「許容」か「将来改善」を記載でよい）。今回は100msのバッファリングを導入して崩れを軽減。

### C. マップ連携（Agent × Map）

- [x] 複数候補のピン表示（現状は先頭 1 本のみ）— 優先度・実装方針は `07-map.md` と兼ね合い。（複数ピンは 07-map.md へ委譲）
- [x] Agent 経由でピンを出したあと、Place Sheet やホームモーダルとの遷移をどうするか（仕様メモ）。（Half Size 0.5への自動遷移とカメラの自動追従を実装）

---

## 2. パーソナライズ（Phase 3 — 上記クオリティ改善の後）

- [ ] `chat.summary` の生成・更新パス（固定テンプレ → 将来的に AI 要約）。
- [ ] `UserPreferenceMemory`（Isar または Supabase、方針は `agent_idea.md` と整合）。
- [ ] Analyzer の `memory_update` を保存する Post Process の最小版（失敗しても送信成功は維持）。
- [ ] `search_place` 内でユーザー好みキーワードとの突合（まずはベクトルなしでも可、計画どおり Phase 4 で RAG 本格化）。

**Post Process（ベクトル・RAG・`AgentMessageVector`）は Phase 4 以降で別タスク化。**

---

## 3. ツール（Function Calling / 構造化出力）の拡張

`AgentTools`・`AgentToolExecutor`・Analyzer プロンプトの**セットで**追加する。

優先度はプロダクト次第。候補の例:

- [ ] ルート・所要時間（Mapbox Directions 等）— `07-map.md` Navi と連携しやすい。
- [ ] 電車・駅（ODPT / 駅すぱ等）— `agent_idea.md` の「日本は coming soon」節と整合。
- [ ] ニュース検索（Tavily 等）— API キー・コスト管理。
- [ ] 営業時間・詳細 POI（Foursquare 等）— Mapbox との利用規約の整理。

**注意**: 利用規約上 Google Maps 系は使わない方針（`agent_idea.md`）。

---

## 4. 入力エリア・サジェスト（UX）

- [x] 条件を満たしたら `SearchSuggestion` を非表示にする（例: 一定文字数以上、句点「。」入力、送信エラー検知など—**仕様を一文で固定してから実装**）。（50文字以上、または「。」「、」「.」「,」「改行」で非表示）
- [ ] 添付上限・文字数上限（プラン別は `agent_idea.md` の表）— 実装時は `input_area` とバリデーションをセットで。

---

## 5. プロダクト・運用（後からでもよい）

- [ ] プラン別: 生成回数・トークン・添付枚数の制限と UI 表示。
- [ ] バックグラウンド生成（`agent_idea.md`）— 優先度が上がったら分割タスク。
- [ ] 広告表示位置（チャット間バナー等）— 別タスク。
- [ ] シークレットチャット・スクリーンショット検知 — 別タスク。

---

## 6. 品質・メンテ

- [ ] 主要フロー（単一ツール / 複合ツール / ツールなし）の手動テスト観点を README か本ファイルに短く。
- [ ] モデル名・`GEMINI_API_KEY` は環境依存のため、本番ビルド手順のどこかに記載があるか確認。
