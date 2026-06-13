# 11-modal.md

## 目的
Googleマップのような、複数レイヤーのモーダルが重なり合いながら高さが変わり、かつマップの操作も可能（非暗転）なUIを実現する。
Navigator（画面遷移）ベースのアプローチを廃止し、「表示中のシートのスタック（履歴）状態」と「各シート独立のコントローラー」を組み合わせた設計に変更する。


## やりたいこと


## TODO

- [x] **0. PoC (Proof of Concept) の作成と動作確認**
  - [x] `lib/features/home/modal/home_modal_state.dart` に最小限の状態管理（`SheetStackNotifier`）を作る。
  - [x] 既存のUIを壊さないように、仮の空のページやデバッグ用のダミーボタンを置いて、2色のシンプルなダミーシート（例: 赤いSheetAと青いSheetB）を開き合うテストを実装する。
  - [x] 「SheetAの上にSheetBが乗る」「SheetBを閉じるとSheetAが元のサイズに戻る」挙動が成立するか、エミュレータで確認する。
  - [x] lib/features/home/components/pseudo_home_search_bar.dartのGestureDetectorをタップすることで開けるようにする。

- [x] **1. 状態管理（Riverpod）の設計と実装**
  - [x] `lib/features/home/modal/home_modal_state.dart` に、`ModalLayer` クラスを作成する（`id`, `type`, `args`, `savedSize` を保持）。
  - [x] シートの履歴を `List<ModalLayer>` で管理する `Notifier`（例：`HomeModalNotifier` / `SheetStackNotifier`）を作成する。
  - [x] `push` メソッドの実装：
    - Place から Place への遷移時は、スタックを増やさずトップのデータを上書きする。
    - 新規に上に乗る場合は、現在のトップシートの高さを `savedSize` に保存し、新しいシートを `List` の末尾に追加する。
  - [x] `pop` メソッドの実装：
    - `List` の末尾を削除し、前のシートをトップに戻す。

- [x] **2. UIの構造変更（Navigatorの廃止とStack化）**
  - [x] `lib/features/home/home_page.dart` で、モーダル部分の表示を `Navigator` から `Stack` に変更する。
  - [x] `sheetStackProvider`（`SheetStackNotifier`）の状態を購読し、`List` に含まれるシートを順番に `Stack` に並べて描画する。
  - [x] 各シートをビルドする際に、自分が一番上（アクティブ）かどうかを示すフラグ（例：`isActive`）を渡す。

- [x] **3. 各種モーダル（Sheet）の改修・作成**
  - [x] **Agent chat sheet modal (`AgentSheet`) の作成**
    - [x] 既存のモーダルの暗転しない方式を採用し、モーダル表示中もmapを触ることができるようにする。
    - [x] `isActive` フラグを受け取り、`false` になったら最小化（縮小）するアニメーションを実装する。
    - [x] `isActive` が `true` になったら、状態に保存された `savedSize` の高さへ復元するアニメーションを実装する。
    - [x] `isActive` が `false` になった際に、フォーカスを外す（キーボードを閉じる）処理を追加する。
  - [x] **Place sheet modal (`PlaceSheet`) の作成**
    - [x] 既存のモーダルの暗転しない方式を採用し、モーダル表示中もmapを触ることができるようにする。
    - [x] `isActive` フラグに応じた最小化・復元アニメーションを実装する。
  - [x] **Route sheet modal (`SheetRoute`) の作成**
    - [x] 既存のモーダルの暗転しない方式を採用し、モーダル表示中もmapを触ることができるようにする。
    - [x] `isActive` フラグに応じた最小化・復元アニメーションを実装する（[`HomeSheetStackOverlay`](lib/features/home/modal/home_sheet_stack_overlay.dart) の `_SheetStackLayer` でレイヤー共通）。

- [x] **4. Coordinator の改修と副作用の整理**
  - [x] [`HomeSheetCoordinator`](lib/features/home/modal/home_sheet_coordinator.dart)（`homeSheetCoordinatorProvider`）で [`sheetStackProvider`](lib/features/home/modal/home_modal_state.dart) へ `push` するオープン処理に統一した（`openAgent` / `openPlace`）。閉じる操作は [`SheetStackNotifier.pop`](lib/features/home/modal/home_modal_state.dart) を使用。
  - [x] スタックが空になったときの副作用（フォーカス解除、Agent 選択解除）を [`SheetStackNotifier`](lib/features/home/modal/home_modal_state.dart) 内 `_applyEmptyStackSideEffects` に集約。Map ピン削除は Place シートが閉じたタイミングで行うように修正した。

- [x] **5. 不要になった旧コードの削除**
  - [x] `lib/features/home/old_modal/` 内の不要なコード（`Navigator` ベースの処理、古い `HomeModalState` など）を削除・クリーンアップする。

