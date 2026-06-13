# デバッグ報告 — 2026-03-22（パフォーマンス / jank 調査）

## 目的

地図・場所シート・投稿表示まわりで `SLOW_FRAME` や Raster 負荷が気になるため、原因の切り分けと改善案の検討を行った。

## 結論（今日の判断）

- **操作中のカクつきは体感できなかった**（ログ上の閾値超えと体感が一致しないケースがあった）。
- そのため **本セッションで入れた変更は「Undo All」で戻す**方針とする。
- ただし **調査で得た切り分け手順と注意点は、次回のデバッグ資産として残す**（本書）。

### 他のチャットとの違い（precache を主戦場にしない）

**他のセッション**では、パフォーマンス改善の話題として **画像の `precache`（先読み・デコードタイミング）**に踏み込むことが多かった。

**今回の Cluemap 調査**では、主軸はそこではない。**地図（Platform View）・モーダル／シートの更新・DevTools での UI と Raster の分離**など、**別レイヤーのボトルネック**を優先して見た。`precache` や画像パイプラインは引き続き有効な打ち手の一つだが、**常に第一候補というわけではなく**、フレーム分解で「Raster が画像由来か／地図由来か／UI build か」を先に確認する方が、このアプリでは筋が良い。

---

## 次回すぐ使える：原因の切り分け手順

### 1. DevTools のフレームで「UI」と「Raster」を分ける

| 見え方 | 意味 | 次に疑うこと |
|--------|------|----------------|
| **UI（Build）が高い** | Dart 側の build / layout / ロジック | `setState` の範囲、リスト、遷移、Rebuild Stats |
| **Raster が高い** | GPU / 合成 / テクスチャ周り | 地図（Mapbox）、大きな画像、レイヤー、Impeller 側 |

**例**: UI が ~1ms、Raster が ~14ms のフレームは **ウィジェットの build ではなく GPU 側**が支配的。

### 2. Debug と Profile の役割を分ける

- **Debug**: Rebuild Stats、ウィジェット数、構造の把握向き。**絶対 ms は信頼しない**（オーバーヘッドで build が膨らむ）。
- **Profile**: **実際のフレーム時間（ms）**の判断向き。体感と突き合わせるときはこちら。

### 3. アプリ内ログ（`cluemap_perf`）の読み方

- `SLOW_FRAME` の **`last=…` と `ageMs=`** は「直前に記録した操作」のスナップショット。**そのフレームの直接原因と 1:1 ではない**（遅延・別スレッド・古いラベルのまま等）。**再現手順（ユーザー操作）**の方が優先。
- **`class=`**（`perf_context.dart` の `perfClassifyFrameMs`）は grep 用の大まか分類。閾値は調整可能。

参照:

- `lib/shared/debug/perf_timeline.dart` — `perfRegisterFrameTimings` / `perfLog` / `perfInstant`
- `lib/shared/debug/perf_context.dart` — `perfSetInteraction` / `perfInteractionSnapshot` / `perfClassifyFrameMs`

### 4. logcat の保存（Android）

`tool/perf_sample.sh` で操作後に `cluemap_perf` をファイルへ保存できる。`adb` が PATH に無い場合は `ANDROID_HOME` または macOS の典型パス `~/Library/Android/sdk/platform-tools/adb` を参照する旨がスクリプト内に記載されている。

---

## 本セッションで検討・試行した論点（次回のヒント）

以下は **コードに残す／戻すは別**として、「地図＋シート＋画像」アプリでよく出る論点として記録する。

1. **画像の解像度制御（`memCacheWidth` / `memCacheHeight`）**  
   Raster 負荷を下げられる一方、**アスペクト比や `BoxFit` と組み合わせたときに見た目が崩れる**（伸びる等）リスクがある。見た目検証が必須。

2. **モーダル／シートの更新**  
   ドラッグなど高頻度更新で **`setState` が広い subtree を巻き込む**と UI 側のコストが出る。狭い更新（例: `ValueNotifier` + 局所 `ListenableBuilder`）は有効なことがあるが、**可読性・好みとのトレードオフ**。

3. **`ref.listen` を `build` 内で毎回登録しない**  
   Riverpod では **`listenManual` をライフサイクルに寄せる**など、リスナの重複登録を避けるのが定石。

4. **地図＋ Platform View**  
   Mapbox 等は **Raster や合成コストが乗りやすい**。「ゼロにする」より **許容ライン（体感・端末）**で切るのが現実的なことが多い。

---

## 「ログに出る jank を必ず直すか？」

- **必須ではない**場合がある。特に Raster が **11〜16ms 程度**で張り付いているだけなら、**60fps 厳密モードでは SLOW に見えても体感で気にならない**ことはある。
- **直すべき信号**: ユーザーが触る主要フローでカクつく・操作が遅れる・低スペック端末で顕著、**Raster/UI が数十 ms 級でスパイク**するなど。

---

## 次回デバッグのおすすめチェックリスト

1. **問題のシナリオを 1 つに絞る**（例: 場所シートを開いてスクロール、シートをドラッグ、投稿を表示）。
2. **Profile で再現**し、フレームチャートで **UI vs Raster** を確認。
3. **Raster なら** 画像・地図・合成・影などを疑い、**一時的な無効化や枚数制限**で A/B。
4. **UI なら** Rebuild Stats で **どの subtree が再構築されているか**を見てから、`setState` / `listen` の範囲を検討。
5. **`last=` に一喜一憂せず**、**操作ログと DevTools のタイムライン**で裏取り。

---

## 次回の予定：map の無いページで modal / sheet を検証する

**狙い**: 地図（Mapbox / Platform View）由来の **Raster 負荷**と、**モーダル・シート・ドラッグ更新**由来の **UI（Build）負荷**を分離して見る。

**注意（`MainNavigation`）**: 下部タブは `IndexedStack` で各タブの子を **保持**するため、別タブに切り替えただけでは **`HomePage` 上の地図がツリーから消えるとは限らない**。map を完全に外した比較にするなら、次のどちらかが確実。

- **専用ルート**: `GoRouter` にデバッグ用のパス（例: `/perf-ui-shell`）を追加し、`Scaffold` ＋ 検証したい `modal` / `sheet` だけの薄いページを表示する（`kDebugMode` や `--dart-define` で本番から隠す）。
- **同一セッションで map をマウントしない画面**: 認証済みのまま遷移できる **地図ウィジェットを含まない**ページだけをルートとして開く。

**比較の観点**: 同じ操作（シートのドラッグ、開閉、内部スクロール）を **map あり（現行ホーム）**と **map なし**で繰り返し、DevTools の **UI ms / Raster ms** と `SLOW_FRAME` の傾向がどう変わるか。

---

## 変更の扱い（本書作成時点）

- 本日のチャットに伴う **ワークスペースの変更は revert（Undo All）予定**。
- 本ファイルは **調査メモ・再開用**として `docs/report/` に残す。
