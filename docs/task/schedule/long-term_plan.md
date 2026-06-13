# Cluemap 長期計画

今日: 2026-05-29

---

## フェーズ構成

### Phase 1 — Calendar + Plan（6月）

目標: Calendar 画面と Plan 作成の骨格を動かす

- CalendarPage 骨格 + ボトムナビ再編（Account → Calendar）
- DAY タイムラインに自分の投稿 + Plan を表示
- Plan DB（posts.post_type='plan'、plan_members テーブル）
- Plan 作成シート（タイトル / 日時 / 場所）
- Plan → DM カード送信（半手動）
- DM UI の仕上げ（チャットバブル・引用ボタンバグ・未読表示）

受け入れ条件: 投稿2件 + Plan1件が DAY タイムラインに並ぶ。DM で Plan カードが送れる。

---

### Phase 2 — Map に投稿ピン（7月）

目標: 地図上に他ユーザーの人気投稿が表示される

- Supabase に rpc_visible_posts を作成（bbox + スコア上位60件）
- onMapIdle + debounce で bbox 取得 → RPC 呼び出し
- MapPostThumbnailWidget を PointAnnotation に変換
- ズーム段階に応じた表示切り替え（クラスタ → サムネ）
- Mapbox Studio スタイル調整（POI を潰さない）

受け入れ条件: ズーム14以上で他ユーザーの投稿サムネが地図に出る。

---

### Phase 3 — 通知（8月）

目標: DM 着信 + Plan 招待のプッシュ通知が届く

- iOS 通知許可フロー
- Edge Function: DM 着信プッシュ送信
- Edge Function: Plan 招待プッシュ送信
- Agent からの想起通知（頻度低、任意）

受け入れ条件: バックグラウンドで DM を受けるとプッシュが届く。

---

### Phase 4 — Agent 強化 + Map 精度向上（9月）

目標: Agent が Plan を提案できる。地図の体験を磨く。

- Agent ツール: create_plan_draft（ユーザーの投稿コンテキスト参照）
- 過去投稿を contextInfo に渡す経路
- 友達の投稿を地図に薄く表示（relationship_tags）
- UI 全体の統一・バグ修正スプリント

---

### Phase 5 — TestFlight クローズドβ（10月）

目標: 身近な数人に渡せる状態

- App Store Connect 設定
- TestFlight 配布
- フィードバック対応

---

### Phase 6 — App Store 申請（11月）

目標: 公開

---

## 優先順位の考え方

Calendar と Plan を先に作る理由:
- Cluemap のコアループ（投稿 → AI → Plan + DM → 出会い）の中心にある
- Map の投稿ピンより先に「自分が使う理由」を作る
- Plan が動くと DM の存在意義も高まる

通知を Phase 3 にする理由:
- Plan と DM が動いてから通知を設計する方が、何を通知すべきか明確になる
- DB とロジックが固まる前に Edge Function を作っても後で作り直しになりやすい
