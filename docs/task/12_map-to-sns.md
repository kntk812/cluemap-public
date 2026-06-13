# 12 Map UI（発見の地図）

## 確定した決断ログ（Decision Log）

| 項目 | 決定 | 日付 |
|------|------|------|
| Map の主役 | 他ユーザーの人気投稿（スコア上位）。自分の投稿はスコア次第で出ることもあるが基本は Calendar | 2026-05-27 |
| 友達の投稿 | MVP から出す（relationship_tags で友達判定、薄く） | 2026-05-27 |
| 上部バナー（相性の良い人等） | MVP では表示しない | 2026-05-27 |
| Plan の Map 表示 | 当日の自分の Plan のみ薄く（友達の Plan は MVP 外） | 2026-05-27 |
| 自分の投稿の扱い | スコアに応じて出ることもある。基本の閲覧は Calendar | 2026-05-27 |

---

## 未決のまま残っているもの

- ai_suggestions テーブルの作成タイミング（MVP 後回し候補）
- シャドウレイヤーを Mapbox Studio GeoJSON にするか Flutter Annotation だけにするか
- ズーム閾値の最終数値（実機で調整）

---

## このタスクで決めたこと（2026-05 まとめ）

- Map の主役は「他ユーザーの人気投稿」。Instagram 的なフィードではなく、地図上で偶然に出会う体験。
- 自分の投稿は Calendar が主な閲覧場所。Map にはスコア次第で出ることもある。
- 出会い・遊びの誘いは Map 上の大きなピンではなく、DM と Plan で起こす。
- POI（店名ラベル）を潰さない。投稿ピンは POI の上に乗る、ではなく共存する設計。
- 上部バナー（相性の良い人）は今は表示しない。

参照: docs/cluemap_overview.md, docs/task/10-plan.md, docs/task/13_update_ui.md

---

## Phase 0 — 設計メモ（確定）

### 地図に載せる情報の優先順位

1. ベース地図 + POI（常に読める。消さない）
2. 他ユーザーの人気投稿（スコア上位・bbox内・主役）
3. 友達の投稿（relationship_tags 経由、薄く・件数制限）
4. 自分の投稿（スコア次第で出る。小さめ / 控えめ）
5. 自分の当日 Plan（薄いピン。タップで Plan 詳細）
6. AI 提案（後回し。ai_suggestions テーブル未作成なら省略）

### スコア定義（MVP）

```
score = reaction_count * 3 + comment_count * 2 + (has_image ? 1 : 0) + recency_bonus
recency_bonus = max(0, 7 - days_since_post)  -- 7日以内に加点
```

### ズーム段階と表示種別（目安・実機で調整）

| zoom | 表示 |
|------|------|
| < 11 | 非表示 or 薄いヒートマップ |
| 11–13 | クラスタバッジのみ（「3」「6」等） |
| 14–15 | 小サムネ（他ユーザー人気投稿のみ） |
| 16+ | 小サムネ + 自分の投稿ドット + Plan ピン |

### 投稿種別と地図表現

| 種別 | 表示 |
|------|------|
| 他ユーザー人気写真投稿 | 角丸小サムネ（主役） |
| 他ユーザーテキスト投稿 | 小さな吹き出し |
| 友達の投稿 | 薄い小サムネ or ドット |
| 自分の投稿 | ドット（スコア次第でサムネ） |
| Plan（自分・当日） | カレンダーアイコンの薄いピン |

---

## Phase 1 — Mapbox Studio / スタイル

- [ ] Mapbox Studio でシャドウ用レイヤー（ヒント用シンボルレイヤー）を作成
- [ ] スタイル URI を dev / prod で確認し、Flutter の `styleUri` と一致させる
- [ ] POI（`poi-label`）の可読性を壊さないルールをスタイル側メモに残す
- [ ] ライト / ダーク両モードでの視認性確認

---

## Phase 2 — データ取得 RPC（Supabase）

### RPC インターフェース案

```sql
-- 関数名: rpc_visible_posts
-- 引数:
--   min_lng double precision, min_lat double precision,
--   max_lng double precision, max_lat double precision,
--   zoom_level integer,
--   result_limit integer default 60
-- 返却:
--   post_id uuid, lat double precision, lng double precision,
--   post_type text, thumb_url text, score integer,
--   is_own boolean, is_friend boolean
```

### 実装チェックリスト

- [ ] `rpc_visible_posts` を Supabase に作成
  - PostGIS ST_Intersects で bbox 絞り
  - place_id ごと代表1件（score 降順）
  - score 計算（reaction_count, comment_count, has_image, recency_bonus）
  - is_own: user_id = auth.uid()
  - is_friend: relationship_tags で相互タグ確認（RPC か JOIN）
- [ ] bbox 取得関数（Flutter 側）: `mapboxMap.cameraState` から緯度経度を取り出す
- [ ] 自分の当日 Plan 取得: `posts` where `post_type='plan'` and `post_at::date = today`
- [ ] `relationship_tags` を使った友達 user_id リストを共通 RPC に切り出す（10-plan と共有）
- [ ] ai_suggestions は MVP では実装しない（テーブルなければ省略）

---

## Phase 3 — 地図スクロール・更新ロジック

- [ ] `onMapIdle` + debounce 250ms でのみ再取得
- [ ] 前回 bbox との IoU > 0.7 なら再取得スキップ
- [ ] 進行中リクエストをキャンセル（古いレスポンスで Annotation を上書きしない）
- [ ] Annotation の diff 更新（id 単位。毎回 deleteAll しない）
- [ ] 取得 bbox を表示範囲の 1.2 倍に広げてプリフェッチ
- [ ] zoom 段階の変化（例: 13→14）は必ず再取得

---

## Phase 4 — マーカー / Widget（Flutter）

- [ ] カスタムマーカー Widget を `lib/features/map/widget/` に切り出す
  - `MapPostThumbnailWidget`（他ユーザー / 友達の写真投稿）
  - `MapTextBubbleWidget`（テキスト投稿）
  - `MapOwnDotWidget`（自分の投稿・小さなドット）
  - `MapPlanPinWidget`（自分の当日 Plan）
  - `MapClusterBadgeWidget`（「3」「6」バッジ）
- [ ] Widget → `dart:ui` で PNG バイト列 → `PointAnnotation.image` に登録するパイプライン
- [ ] タップ → Place Sheet または投稿詳細への導線
- [ ] 既存 `map_pin.dart`（検索結果ピン）とは別レイヤーで管理
- [ ] POI 抑制: 投稿のある mapbox_id のみ `poi-label` opacity を 0.3 に下げる

---

## Phase 5 — ホーム Map UX

- [ ] 上部バナーは MVP では非表示（UIの枠を消す or 空のまま）
- [ ] 中央 CTA「いまの瞬間をシェア」→ 投稿作成（AI 用メモであることを UI で示す）
- [ ] 検索バーのコピーを l10n + 仕様に合わせる
- [ ] 地図コントロール（コンパス・現在地）の配置をモックに合わせる
- [ ] 位置情報・オフライン復帰時の Annotation 再取得

---

## Phase 6 — AI / Plan との接続（Map 側）

- [ ] 投稿が AI メモリに入ったことをユーザーに見せる（Agent が過去の店を引用）
- [ ] Agent から Route シートは起動しない（Place Sheet の「ルート」のみ）
- [ ] 自分の当日 Plan を薄く表示（`MapPlanPinWidget`。タップで Plan 詳細）
- [ ] 友達の Plan を地図に出すのは MVP 外

---

## 検証

- [ ] 渋谷〜新宿ズームで他ユーザーの人気投稿ピンが表示される
- [ ] FPS が目視で問題ない（60fps 維持 or 明らかなガタつきなし）
- [ ] 投稿 0 件エリアで地図として使える（POI が読める）
- [ ] 友達 0 人 + 自分の投稿 0 件でも Map が壊れない
- [ ] 自分の当日 Plan が薄く出る
- [ ] ライト / ダーク両モードで可読性がある

---

## やらないこと（このタスクでは）

- 全ユーザーの大きな写真ピンを常時表示
- 上部バナー（相性の良い人、AI 提案）の表示
- ai_suggestions テーブルの作成 + 表示
- Agent から経路シートを直接開く function calling
- 友達 / 他人の Plan を Map 上に常時表示
- フィード型の無限スクロール
