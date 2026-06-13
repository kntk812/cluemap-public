# Cluemap（クルーマップ）

> 地図 × AI × ゆるいつながりをテーマにした、位置情報ベースのモバイル SNS アプリ（個人開発 / ポートフォリオ用）

![Flutter](https://img.shields.io/badge/Flutter-Dart_3.5-02569B?logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Postgres_%2B_RLS-3FCF8E?logo=supabase&logoColor=white)
![Mapbox](https://img.shields.io/badge/Map-Mapbox-000000?logo=mapbox&logoColor=white)
![Gemini](https://img.shields.io/badge/AI-Gemini_2.5_Flash-4285F4?logo=google&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-iOS_%7C_Android-lightgrey)

---

## 目次

1. [作成物の説明](#1-作成物の説明)
2. [担当した役割](#2-担当した役割)
3. [直面した課題と解決方法](#3-直面した課題と解決方法)
4. [技術情報](#4-技術情報)
5. [環境構築](#5-環境構築)
6. [実装状況（正直ベース）](#6-実装状況正直ベース)

> 📸 スクリーンショットは後日追加予定（プレースホルダ）
> | ホーム（地図） | AI エージェント | DM | プロフィール |
> | :---: | :---: | :---: | :---: |
> | _(screenshot)_ | _(screenshot)_ | _(screenshot)_ | _(screenshot)_ |

---

## 1. 作成物の説明

**Cluemap** は、「地図上で人の投稿に偶然出会い、足跡として記録していく」体験を中心に据えた、Flutter 製の位置情報 SNS アプリです。

### 目的・背景

一般的なマッチングアプリの「スコア・スワイプ・おすすめ」型の出会いに抵抗を持つ層（10代後半〜20代前半）をターゲットに、**「出会いを目的にしない出会い SNS」** というコンセプトで設計しました。3 つの軸で構成しています。

- **AI × 投稿** … 投稿は「見せるため」ではなく「AI に自分の好みを教えるため」。投稿を重ねるほど AI が街の使い方・好みを学び、次の行き先を提案する。
- **地図（発見・記録）** … Mapbox 地図で他ユーザーの投稿に偶然出会い、自分の足跡として記録する。
- **Plan + DM（つながり）** … 自動マッチングではなく、遊びの誘い（Plan）と 1:1 / 少人数 DM で関係を深める。

技術的には、**Flutter（dev/prod の Flavor 構成）+ Supabase（Auth / Postgres + RLS / Storage / Edge Functions / Realtime）** をベースに、地図（Mapbox）・経路（Mapbox Directions / Geoapify）・生成 AI（Google Gemini）を統合した、実運用を想定したフルスタック構成になっています。

> コンセプト詳細: [docs/cluemap_concept.md](docs/cluemap_concept.md) / 全体仕様: [docs/cluemap_overview.md](docs/cluemap_overview.md)

---

## 2. 担当した役割

**個人開発のため、企画・設計・実装・インフラまで全工程を一人で担当しました。**

| 工程 | 担当内容 |
|------|----------|
| 企画・コンセプト設計 | ターゲット定義、プロダクトコンセプト（[docs/](docs/) に設計ドキュメント群を整備） |
| クライアント設計 | Riverpod による状態管理、go_router によるルーティング、feature 単位のディレクトリ設計 |
| UI 実装 | 地図・投稿・DM・AI チャット・認証・プロフィールの各画面 |
| バックエンド設計 | Supabase の Postgres スキーマ、RLS ポリシー、DB トリガ、PostGIS、Edge Functions |
| AI エージェント実装 | Gemini を用いた「入力解析 → ツール実行 → 応答合成」パイプライン、Function Calling |
| 地図・経路機能 | Mapbox 地図描画、場所シート、経路プレビュー（車・徒歩・自転車・公共交通） |
| インフラ・ビルド | iOS / Android の dev/prod Flavor 構成、環境変数の注入設計、秘密情報の分離 |
| 多言語対応 | flutter_localizations + ARB（日本語 / 英語） |

クライアントは `lib/features/` 配下を **機能（feature）単位** で分割し、各機能内をさらに `component`（UI）/ `operation`（ロジック）/ `repository`（データアクセス）に整理しています。

```
lib/features/
├── auth/        認証（電話番号 + SMS、オンボーディング）
├── home/        ホーム（地図 + 検索 + シートオーバーレイ）
├── map/         Mapbox 地図・場所シート・経路プレビュー
├── post/        投稿作成・削除・リポジトリ
├── add/         投稿追加フロー
├── dm/          DM（会話 / スレッド / フォルダ / ローカルキャッシュ）
├── agent/       AI エージェント（Gemini パイプライン + ツール）
├── account/     プロフィール・アカウント設定
├── calendar/    Plan / カレンダー（UI）
├── explorer/    エクスプローラー（Coming Soon）
└── notification/通知
```

---

## 3. 直面した課題と解決方法

### 課題1: RLS によりクライアントからの初期データ INSERT が拒否される

**問題**: Supabase の Row Level Security を有効にした状態では、サインアップ直後にクライアントから `public.users` / `public.profiles` の行を直接 INSERT しようとすると拒否され得る。一方で、これらのポリシーを緩めるとセキュリティが破綻する。

**原因**: 認証直後の「行がまだ存在しない」状態と、RLS の「自分の行しか触れない」制約が衝突する（鶏と卵の問題）。

**解決**: 権限分離を徹底し、初期化処理を **`service_role` 権限の Edge Function** に委譲しました。

- `init-user-profile` … SMS 検証完了後に最小限の行を初期化
- `finalize-onboarding` … 表示名・生年月日・ハンドルを確定
- `get-profile` … プロフィール取得（404 時に初期化へフォールバック）

さらに、Edge Function が古いアクセストークンを `Invalid JWT (401)` で弾くケースに備え、**401 を検知したら一度だけセッションをリフレッシュして再試行**するラッパー（`_invokeFunctionWithRefresh`）を実装し、キー更新やセッション失効に対する UX 耐性を確保しました。

> 実装: [lib/features/auth/auth_provider.dart](lib/features/auth/auth_provider.dart)

### 課題2: 投稿削除時の「関連テーブル × Storage 実ファイル」の整合性

**問題**: 投稿（`posts`）には画像（`post_images`）・場所紐づけ（`post_places`）・リアクション・コメントなど複数の関連テーブルと、Storage 上の実画像ファイルがぶら下がる。クライアントから個別に削除すると、途中失敗で**孤立データやオーファンファイル**が残る。

**解決**: 削除を **`delete-post` Edge Function** に一本化し、サーバー側で関連テーブルの削除（`SECURITY DEFINER` 関数で RLS をバイパスして一貫削除）と Storage 実ファイルの整理をまとめて行う設計にしました。クライアントは `post_id` を渡すだけで、整合性はサーバーが担保します。

> 実装: [lib/features/post/repository/posts_repository_delete_impl.dart](lib/features/post/repository/posts_repository_delete_impl.dart) / スキーマメモ: [docs/sql_editor/tables/posts.md](docs/sql_editor/tables/posts.md)
> （関連: チャット既読同期や相互タグも `SECURITY DEFINER` 関数 + トリガで RLS 再帰を回避する設計を採用）

### 課題3: 地図上に大量の投稿を破綻なく表示する

**問題**: 同一エリアに数百〜数千の place / post が存在し得る一方、画面に同時表示できるリッチピンは数十件が限界。全件描画は不可能。

**解決方針（3段フィルタ）**:

1. **サーバー（PostGIS）** … 表示中の bbox + zoom + 上限件数を引数に取る RPC（`map_posts_in_bbox` 等）で取得。ズームに応じて件数を段階的に制限。
2. **クライアント** … 画面ピクセル上の重なり回避、ズーム段階で heatmap → クラスタ → 個別ピンを切替。
3. **プロダクト** … スコア上位だけでなくランダム混入で「偶然感」を演出（コンセプト整合）。

Mapbox 上では **A: ベース POI / B: GeoJSON データレイヤ（密度・heatmap）/ C: カスタム画像 Annotation（主役ピン）** の 3 層に役割分担する方針です。
（※地図上の投稿ピン表示は現在 **設計・UI モック段階**。詳細は [docs/cluemap_overview.md](docs/cluemap_overview.md) の「8. 地図体験」を参照）

### 課題4: 秘密情報をリポジトリに含めず、dev/prod を安全に切り替える

**問題**: API キーやトークンを誤ってコミットしたくない。かつ dev/prod で別プロジェクト・別キーを使いたい。

**解決**:

- 実行時に `--dart-define=FLAVOR=dev|prod` を渡し、`assets/env/.env.dev` / `.env.prod` を出し分けて `flutter_dotenv` でロード。
- Android は `productFlavors`（`applicationIdSuffix`・別 `app_name`）、iOS は `xcconfig`（`net.cluemap.app.dev` 等の別 Bundle ID）で分離。
- 秘密情報は **`.gitignore` で追跡対象外**（`assets/env/.env.*` と `ios/config/*.xcconfig`）。リポジトリには値の入っていない **`.env.example` のみ**を含める。

> 実装: [lib/main.dart](lib/main.dart) / [android/app/build.gradle](android/app/build.gradle) / [ios/](ios/)

---

## 4. 技術情報

### アーキテクチャ全体像

```
┌──────────────────────────── Flutter (iOS / Android) ────────────────────────────┐
│  UI: Material 3 / DMSans / l10n(ja,en)                                            │
│  状態管理: Riverpod        ルーティング: go_router(セッション+プロフィールで redirect)│
│  ローカル DB: Isar(AIチャット履歴) / shared_preferences / 画像キャッシュ            │
└───────┬───────────────────┬───────────────────┬───────────────────┬─────────────┘
        │                   │                   │                   │
        ▼                   ▼                   ▼                   ▼
   Supabase            Mapbox            Google Gemini        Geoapify
 ┌──────────────┐  ┌─────────────┐   ┌──────────────────┐  ┌────────────┐
 │ Auth(電話番号)│  │ Maps        │   │ gemini-2.5-flash │  │ 公共交通    │
 │ Postgres+RLS │  │ Directions  │   │ Function Calling │  │ ルーティング│
 │ +PostGIS     │  │ Search      │   │ ストリーミング    │  │ (任意キー)  │
 │ Storage      │  └─────────────┘   └──────────────────┘  └────────────┘
 │ Edge Funcs   │
 │ Realtime     │
 └──────────────┘
```

### 使用モデル・API

| 種別 | 採用技術 | 用途 |
|------|----------|------|
| 生成 AI | **Google Gemini（`gemini-2.5-flash`）** via `google_generative_ai` | エージェントの応答生成・入力解析・Function Calling |
| 地図 | **Mapbox**（`mapbox_maps_flutter`） | 地図描画・場所検索（Search）・経路（Directions） |
| 公共交通ルーティング | **Geoapify Routing API** | 公共交通の経路（`GEOAPIFY_API_KEY` 未設定時はフォールバック） |
| BaaS | **Supabase** | Auth / Postgres / Storage / Edge Functions / Realtime |
| ジオ DB | **PostgreSQL + PostGIS** | `places.geom`、bbox RPC による地図クエリ |

### AI エージェントの実装方式

エージェントは単発のプロンプト投げではなく、**4 段パイプライン**で構成しています。

```
ユーザー入力(テキスト+画像)
  → ① Analyzer    : Gemini の responseSchema で意図解析し tool_calls を JSON 抽出
  → ② Executor    : search_place / get_weather などツールを実行
  → ③ Composer    : ツール結果を文脈に注入し、Gemini ストリーミングで応答生成
  → ④ PostProcess : 整形・保存（Isar にローカル履歴）
```

- **Function Calling**: `search_place`（エリア + キーワードで場所検索）、`get_weather`（座標 or 地名で天気）を `FunctionDeclaration` / JSON Schema で定義。
- **構造化出力**: 入力解析は `GenerationConfig.responseSchema` で `tool_calls` 配列を強制し、パースを安定化。
- **ストリーミング応答**: `startChat` でチャットを開始し、リアルタイムに UI 更新。直近履歴は 10 件にトリミングしてトークン消費を抑制。

> 実装: [lib/features/agent/operation/agent_chat_coordinator.dart](lib/features/agent/operation/agent_chat_coordinator.dart) / ツール定義: [lib/features/agent/operation/generate_ai/helper/agent_tool.dart](lib/features/agent/operation/generate_ai/helper/agent_tool.dart)

### 主要技術スタック

| レイヤ | 採用 |
|--------|------|
| フレームワーク | Flutter / Dart SDK ^3.5 |
| 状態管理 | flutter_riverpod |
| ルーティング | go_router（セッション + プロフィール完成度で自動 redirect） |
| 地図 / 位置 | mapbox_maps_flutter / geolocator |
| ローカル DB | Isar（AI チャット履歴）/ shared_preferences |
| 画像 | camera / image_picker / crop_your_image / cached_network_image |
| 環境変数 | flutter_dotenv（dev / prod Flavor） |
| 多言語 | flutter_localizations + ARB（ja / en） |
| バックエンド | Supabase（Auth / Postgres + RLS / Storage / Edge Functions / Realtime） |

### データベース設計（抜粋）

RLS を全テーブルに適用し、集計やクロステーブル更新は **DB トリガ** と **`SECURITY DEFINER` 関数** で整合性を担保しています。

- ユーザー: `users` / `profiles`
- 場所・投稿: `places`（PostGIS `geom`）/ `posts` / `post_images` / `post_places` / `place_infos` / `place_monthly_posts`（星平均などをトリガ集計）
- インタラクション: `post_reactions` / `post_comments`（カウントはトリガ同期）
- チャット: `chat_conversations` / `chat_members` / `chat_messages` / `chat_channels` / `chat_folders` / `chat_message_reads`
- その他: `ai_suggestions`（地図 AI 提案キャッシュ）/ `mutual_tag_events` / `user_push_tokens`

> スキーマスナップショット: [docs/sql_editor/tables/](docs/sql_editor/tables/)

---

## 5. 環境構築

### 前提

- Flutter SDK（Dart ^3.5.3）
- Supabase / Mapbox / Google AI(Gemini) の各アカウントと API キー
- （任意）Geoapify の API キー（公共交通ルーティングを使う場合）

### 手順

```bash
# 1. 依存関係を取得
flutter pub get

# 2. 環境変数ファイルを用意（.env.example をコピーして各自のキーを設定）
cp assets/env/.env.example assets/env/.env.dev
cp assets/env/.env.example assets/env/.env.prod
#   → 各ファイルに自分の SUPABASE_URL / キー / MAPBOX_PUBLIC_TOKEN / GEMINI_API_KEY を設定
#   → 公共交通を使う場合は GEOAPIFY_API_KEY も追加
#   ※ これらのファイルは .gitignore 済み（コミットされません）

# 3. iOS の Bundle 設定（必要な場合）
#   ios/config/*.xcconfig も .gitignore 済み。各自で用意してください。
```

`.env.example` に含まれるキー（**値は各自で設定**）:

```
SUPABASE_URL=
SUPABASE_PUBLISHABLE_KEY=   # 実行時は anon key を使用
MAPBOX_PUBLIC_TOKEN=
GEMINI_API_KEY=
# （任意）GEOAPIFY_API_KEY=
```

### 起動・ビルド

```bash
# 開発（dev）
flutter run --flavor dev --dart-define=FLAVOR=dev

# 本番（prod）
flutter run --flavor prod --dart-define=FLAVOR=prod

# リリースビルド
flutter build appbundle --flavor prod --dart-define=FLAVOR=prod   # Android
flutter build ios --flavor prod --dart-define=FLAVOR=prod         # iOS
```

> ⚠️ **秘密情報について**: API キー・トークン・Supabase URL の実値はリポジトリに含まれていません。`assets/env/.env.*` と `ios/config/*.xcconfig` は `.gitignore` 済みで、git 履歴もリセット済みです。

---

## 6. 実装状況（正直ベース）

誇張を避けるため、開発中・未実装の機能を明記します。

| 機能 | 状況 |
|------|------|
| 認証（電話番号 + SMS）・オンボーディング | ✅ 実装済み |
| Mapbox 地図 / 場所シート / 経路プレビュー | ✅ 実装済み |
| 投稿作成（カメラ・画像複数・星評価・場所紐づけ） | ✅ 実装済み |
| DM（会話 / スレッド / フォルダ / 未読 / ローカルキャッシュ） | ✅ 実装済み |
| AI エージェント（Gemini パイプライン・ツール・履歴） | ✅ 実装済み |
| プロフィール / アカウント設定 | ✅ 実装済み |
| 投稿削除（`delete-post` Edge Function 連携） | 🟡 実装中 |
| 地図上への投稿ピン表示 | ⬜ 設計・UI モック段階 |
| Plan（カレンダー）/ エクスプローラー / Wiki | ⬜ UI のみ・未実装（Coming Soon） |
| プッシュ通知（FCM） | ⬜ 設計のみ（トークン用テーブルはあるがクライアントは no-op） |
| 課金プラン | ⬜ 設計案のみ・未リリース |

---

## ライセンス / 備考

個人開発のポートフォリオ用リポジトリです。git 履歴はリセット済みで、秘密情報・個人情報は含まれていません。
