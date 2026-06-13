- 07 Map 機能
    - Map × SNS DB設計
        - [ ] `posts` テーブルに `reaction_count` (int, default 0), `comment_count` (int, default 0) を追加するマイグレーションを作成する。
        - [ ] 中間テーブル `post_reactions` (post_id, user_id, reaction_type) を作成し、複合主キーを設定するマイグレーションを作成する。
        - [ ] 中間テーブル `post_comments` (id, post_id, user_id, content) を作成するマイグレーションを作成する。
        - [ ] `post_reactions` に INSERT/DELETE が走った際、`posts.reaction_count` を自動増減させるDBトリガーを作成する。
        - [ ] `post_comments` に INSERT/DELETE が走った際、`posts.comment_count` を自動増減させるDBトリガーを作成する。
        - [ ] AIの提案をキャッシュしておくための `ai_suggestions` テーブルを作成する。

    - Map × SNS 機能 (リアルタイム投稿と提案の表示)
        - [ ] Mapコントローラーから、現在の画面の境界座標（Bounding Box: 北東と南西の緯度経度）とズームレベルを取得する関数を実装する。
        - [ ] Bounding Boxとズームレベルを引数として、該当範囲内の `posts` と `ai_suggestions` を取得する Edge Function（またはRPC）を作成する。
        - [ ] マップのカメラ移動終了時(`onCameraIdle`等)に、debounce(遅延)を挟んで上記関数を呼び出し、再取得するロジックを実装する。
        - [ ] 取得した `posts` データから、①画像投稿（写真＋ユーザーアイコン）のカスタムマーカーWidgetを作成し、マップ上に描画する。
        - [ ] 取得した `posts` データから、②テキストピン（アイコン＋テキスト例:「バーガーを食べに行こう！」）のカスタムマーカーWidgetを作成し、マップ上に描画する。
        - [ ] 取得した `ai_suggestions` データから、③生成AIによるユーザーへの提案のカスタムマーカーWidgetを作成し、マップ上に描画する。

    - Place Sheet 
        - API情報をCluemap独自のサーバーに保存しないにしても、どのAPIにどんなデータがあるかをAPIから取得するたびに保存することについて
        - [ ] location Sheetにtopのinfoの右スクロール section作成
        - [ ] loop text widgetを作成
        
    - Route Navi 機能
        **要件メモ（現在の実装）**
        - 公共交通は「到着できること」を優先（Geoapify 等・API キー任意）。高精度な乗換最適化は後続。
        - 車・徒歩・自転車: **経路プレビューはアプリ内（Mapbox Directions + polyline）**。実走行のターンバイターンは **外部マップアプリ**（`url_launcher`）へ委譲（アプリ内 Navigation SDK は未採用・Maps SDK との依存競合回避）。
        - 出発地は現在地、目的地は Location Sheet（地図タップ / 検索候補選択など）で開いた place。
        - **Agent から Route シートを起動する function calling は採用しない**（チャット上に経路シートが重なるため）。経路は **Place シートの「ルート」**からのみ。経路開始処理は `HomeSheetCoordinator.openRouteForDestination` に集約。
        - Mapbox Directions を主データソースとし、必要な追加 API は段階的に拡張。

        - **A. システム（データ・パイプライン）**
        - [x] RouteRequest / RouteResult の共通モデルを定義（mode: car/walk/bike/transit）
        - [x] 現在地 + place 座標から route request を生成する導線を作成
        - [x] Mapbox Directions で車・徒歩・自転車の経路/時間/距離を取得
        - [x] 公共交通機関 API で transit 経路候補（時間・乗換・徒歩区間）を取得（Geoapify・キー任意）
        - [x] 取得した各モードの結果を同一フォーマットに正規化して UI に渡す
        - [x] mode 切替時の再取得戦略を実装（初期は都度取得、結果は短時間メモリキャッシュ）
        - [x] エラー時のフォールバック方針を実装（再試行・別モード提案・外部地図へ誘導）

        - **B. 地図描画 / 実走行ナビ**
        - [x] 車: map 上に経路 polyline を描画
        - [x] 徒歩: map 上に経路 polyline を描画
        - [x] 自転車: map 上に経路 polyline を描画
        - [x] 公共交通機関: map 上に区間表示（徒歩 + 乗車区間）を描画
        - [x] 「ナビ開始」押下時の遷移仕様を確定して実装（外部マップアプリ起動）
            - [x] car/walk/bike: 外部アプリでターンバイターン（アプリ内ナビ画面は見送り）
            - [x] transit: 案内 UI + 必要に応じ外部地図アプリ連携
        - [ ] 実走行中の再計算（オフルート検知）は外部アプリに委譲（アプリ内では未実装）

        - **C. Location Sheet UI（添付 Figma 準拠）**
        - [x] ナビ専用 Header（戻る、モード切替、共有/設定アクション）を作成
        - [x] モードタブ（車/徒歩/自転車/公共交通機関）の選択 UI を作成
        - [x] 所要時間・到着時刻・距離・料金(取得できる場合)の要約行を作成
        - [x] 経路工程 Frame を作成（出発地、区間、到着地、時刻）
        - [x] 経路 Card を作成（maneuver / 乗換 / 徒歩区間 / 注意情報）
        - [x] 天気・注意バナーを表示（Agent と同じ weather source を利用）
        - [x] 勾配/環境タグ（例: なだらかな上り道）をルールベースで生成して表示
        - [x] 下部 CTA（ナビ開始 / 投稿 / 経由地追加）を実装

        - **D. AI function calling 連携**
        - [ ] `show_route` / `start_navigation` は **未採用**（UI 方針により廃止）
        - [x] place 解決失敗時: 検索候補タップで座標が取れない場合は SnackBar（`map_placeResolveFailed`）。Agent `search_place` で候補が空のときはツール結果に `error: no_places_resolved` を付与。
        - [x] 経路パイプラインは **Place シート「ルート」のみ**（`openRouteForDestination`）。手動タップ・検索経由の place は同一 `MapPlace` → 同一導線。

        - **E. 検証（MVP 完了条件）**
        - [ ] 車・徒歩・自転車で現在地 -> place へのプレビュー・外部ナビ開始を**実機で**確認（リリース前チェックリスト）
        - [ ] 公共交通機関で現在地 -> place の到着導線を確認（キーあり/なしの両方）
        - [ ] 通信失敗・位置情報拒否・API 制限時の挙動を確認
        - [ ] 主要導線（Location Sheet -> 経路表示 -> ナビ開始）の回帰確認

