# パフォーマンス — 原因仮説（2026-03-22）

Profile で観測された **UI / Raster の傾向**と、現行コード上 **同じ挙動を説明しうる要因**を対応付けたメモ。次の「打ち手」を決める前の**特定用**。

---

## 観測の再掲（要約）

| 局面 | 傾向 |
|------|------|
| 起動直後 | **Raster** が非常に高い（例: 75ms 級）。UI は小さいことも多い |
| A（全画面 Place） | 初回は **UI+Raster**、画像が載ったあと **Raster が上下し**、時間とともに落ち着く |
| B（テキストのみモーダル） | **初回だけ UI（Layout が支配的）**、2 回目以降は軽い |
| C（HomeModal + Place） | **UI は高くないことが多い**、**Raster が幅広い**（13〜数十 ms） |
| B→C | ウォーム時はスパイクが少ない |

---

## 原因仮説 1 — 起動時の Raster スパイク

**説明:** 最初の数フレームで、**ウィンドウ全体の初回合成**（Impeller / レイヤー木 / テクスチャ）が走る。Dart の `build` が軽くても **Raster だけ極端に伸びる**パターンと整合する。

**根拠（コード外も含む）**

- `MaterialApp.router` + テーマ + フォント（`pubspec` の DMSans）+ 初回描画は、フレーム単位で GPU 負荷が出やすい。
- `main()` 内の `await`（Supabase、Isar 初期化など）は **最初の描画前に完了**しているため、**「真っ白→一気に描く」**最初のフレームで Raster が乗りやすい。

**特定の進め方**

- DevTools の **Raster** スパイクが **フレーム番号 1〜数付近**に集中するか確認。
- 同じビルドで **2 回目の cold start** と比較（シェーダ／フォントキャッシュの影響切り分け）。

---

## 原因仮説 2 — 投稿画像まわり（A / C での Raster と「落ち着く」）

**説明:** 場所シートに投稿が出ると、`CachedNetworkImage` 経由で **デコード → GPU アップロード**が発生し、**フレームを跨いで Raster が伸びる**。キャッシュや表示枚数が安定すると **Raster が下がる**と整合する。

**根拠（コード）**

- `PlaceSheet` は投稿取得後に `precachePostImages` を呼ぶ（最大先頭投稿から複数枚・バッチ 4）。

```132:150:lib/features/map/component/place/sheet_place.dart
    ref.listen(placePostsProvider(placeId), (prev, next) {
      next.when(
        data: (page) {
          if (mounted) {
            setState(() {
              _posts = page.posts;
              // ...
            });
            final images = page.posts
                .take(3)
                .expand((p) => p.images)
                // ...
            if (images.isNotEmpty) {
              unawaited(precachePostImages(context, images));
            }
```

- `precachePostImages` は署名 URL 取得のあと `precacheImage` を複数回呼ぶ。

```46:60:lib/shared/image/image_precache.dart
  for (var i = 0; i < pathUrlPairs.length; i += batchSize) {
    final batch = pathUrlPairs.skip(i).take(batchSize).toList();
    await Future.wait(
      batch.map((pair) async {
        if (!context.mounted) return;
        await precacheImage(
          CachedNetworkImageProvider(
            pair.url,
            cacheManager: cacheManager,
            cacheKey: supabaseImageCacheKey(bucket, pair.path),
          ),
          context,
        );
      }),
    );
  }
```

- 以前は `IndexedStack` で全画像を同時保持していたが、**表示中の 1 枚のみ**に変更済み（デコード・レイヤー負荷の削減）。
- `_buildImage` は `ImageFromMultiImageFile` → `UnifiedImage` / `CachedNetworkImage`。フル解像度デコードは Raster に効きやすい。
- **追記:** `memCacheWidth` / `ResizeImage` による縮小は **歪みのため採用していない**（`PERF_PLACEHOLDER_IMAGE` での切り分けは引き続き有効）。

**特定の進め方（優先度が高い検証）**

1. **画像を消したビルド**（`WidgetPost` を一時的にプレースホルダーに差し替え）で A/C を再プロファイル → Raster が大きく下がれば **画像パイプラインが主因**と断定しやすい。
2. ~~**1 枚だけ表示**~~ → 実施済み（上記）。
3. 縮小デコードは **縦横比を保つ方法**（例: 長辺だけ指定）がないか、別途検討する余地あり。歪む方式は採用しない。

---

## 原因仮説 3 — B の「初回だけ Layout が重い」

**説明:** モーダルを初めて開くフレームで、`AnimatedSlide` + `Stack` + `DraggableScrollableSheet` + `AnimatedContainer`（角丸・**影**）+ 内部 `Navigator` + `SlidePageRoute` など、**制約の伝播とレイアウト対象が一気に増える**。2 回目以降はツリー・制約が「馴染んで」 Layout が軽くなることがある。

**根拠（コード）**

- `PageDebug` は `AnimatedSlide` で `HomeModal` を載せている。

```85:96:lib/features/debug/page_debug.dart
            Consumer(
              builder: (context, ref, _) {
                final modalKey =
                    ref.watch(homeModalStateProvider.select((s) => s.key));
                return AnimatedSlide(
                  offset:
                      isModalOpen ? Offset.zero : const Offset(0, 1),
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: HomeModal(key: modalKey),
                );
              },
            ),
```

- `HomeModal` は `DraggableScrollableSheet` の子に **`AnimatedContainer` + `BoxDecoration`（角丸 + `boxShadow`）** と `Navigator` を重ねている。

```77:95:lib/features/home/modal/home_modal.dart
          return AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(top: topPadding),
            decoration: BoxDecoration(
              color: white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.op10,
                  blurRadius: 5,
                  spreadRadius: 0,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
```

**特定の進め方**

- DevTools の **Enhance Tracing → Track layouts** をオンにして B を再現し、**どのウィジェットがレイアウトを支配しているか**を見る。
- 一時的に **影を外す / 角丸を単純化**して同じ操作を比較（Layout / Raster のどちらが変わるか）。

---

## 原因仮説 4 — C が A より Raster が目立つ理由

**説明:** C は A と同じ `PlaceSheet` だが、その手前に **モーダル用の装飾レイヤー**（仮説 3）が乗る。合成コスト（レイヤー数・クリップ・影）が増え、**同じ投稿内容でも Raster が上振れしやすい**と説明できる。

**特定の進め方**

- 同じ `MapPlace`・同じデータで **A と C だけ**を比較（他の操作は揃える）。
- `RepaintBoundary` の有無（例: シート本体のみ）を変えた A/B（実装は次フェーズ）。

---

## 原因仮説 5 — `PlaceSheet` の `ref.listen` が `build` 内にあること

**説明:** Riverpod の `ref.listen` は `build` 内呼び出しが公式パターンだが、**依存が変わるたびにリスナが張り直される**挙動は、リビルド頻度と組み合わさると **意図しない再購読・副作用の重複**の疑いがある（※要: 実際にリビルド回数とリスナ回数をログ／Timeline で確認）。

**根拠（コード）**

- `ref.listen(placePostsProvider(placeId), ...)` が `build` の直下にある。

**特定の進め方**

- `listenManual` + `initState` / `dispose` への移動を試す前に、**Rebuild Stats** で `PlaceSheet` のビルド回数を確認。
- 問題が薄い場合は優先度を下げ、**画像・レイアウト**の検証を先に進めるのが無駄が少ない。

---

## 推奨する「原因の切り分け」順（次の一手）

1. **画像の有無**（仮説 2）— プレースホルダー実験で Raster がどれだけ変わるか。  
2. **B の Layout**（仮説 3）— `Track layouts` でホットスポット確認。  
3. **起動 Raster**（仮説 1）— フレーム番号と「初回のみ」かの確認。  
4. **`IndexedStack` 全枚保持**（仮説 2）— 表示 1 枚にしたときの差分。  
5. **`ref.listen` の移動**（仮説 5）— 上記でまだ UI が怪しいとき。

---

## まとめ

- **Raster 中心**の問題は、現状コードだと **投稿画像（デコード・合成・可能なフル解像度）** と **モーダル装飾の合成**が第一候補。  
- **初回だけ Layout** は **モーダル＋シートの冷えたレイアウト木**が第一候補。  
- 「改善したい」場合でも、**上の順で仮説を潰す**と、効果の出る変更に繋がりやすい。
