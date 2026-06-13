# 02 Auth (新規登録・ログイン関連)

よりエラーで詰まることが少なく、理想的なUIを効率的に開発するため、「簡易的なUIの作成 → システム実装 → UIを詰める」の順番で実装を進めます。

## Edge Functions（認証・プロフィールの契約）

詳細は `cluemap_supabase` の README。要点のみ:

- **ゲートウェイの Verify JWT** は `config.toml` で **OFF**（`verify_jwt = false`）。実際の検証は各関数内の `getUser()`。CLI で `functions deploy` するとこの設定がリモートに載るので、ダッシュボードだけ触ると再デプロイで上書きされ得る。
- **`get-profile` が 404**: `public.users` にまだ行がない → `init-user-profile`（冪等）→ 再取得。
- **`finalize-onboarding`**: オンボーディング完了時に必須。`birthdate` は **`YYYY-MM-DD` かつ暦上存在する日**（サーバで検証、無効は 400）。**`public.users` のみ**更新（`profiles` は `init-user-profile` で作成済み・デフォルトで足りる想定）。
- **`handle` 契約**: `init-user-profile` は UID 由来の**仮** handle（英小文字・数字中心）。`finalize-onboarding` で `name` 由来に**確定**（ASCII 英字は**大文字小文字を保持**、数字可）。アプリの表示・入力バリデーションはこのルールに合わせる。
- **`delete-user`**: 成功後の再登録は新しい auth id → 通常どおり `init-user-profile` が必要。

## フェーズ1: 簡易的なUIの作成 (Minimum UI)
- [x] `lib/features/auth/create_user/page_create_user.dart` を作成
- [x] 画面上部にプレースホルダーのインジケータ（後でアニメーション付きにする）を配置
- [x] インジケータの下に `PageView` を配置し、`_controller` を設定
- [x] 各ページのベースとなる `CreateStepWidget(String question, Widget options, Future<void> onNext, bool skip)` を作成（`question` は `l10n` で指定）
- [x] **Step1**: お名前入力
    - 質問: 'あなたのお名前を教えてください。'
    - 入力: TextField (hint: プロフィールに表示する名前)
    - ボタン: 次へ (skip: false)
- [x] **Step2**: 生年月日入力
    - 質問: 'ありがとうございます。次に、生年月日を教えてください。'
    - 入力: TextField または DatePicker
    - ボタン: 次へ (skip: false)
- [x] **Step3**: プロフィール画像アップロード
    - 質問: 'プロフィール画像をアップロード'
    - 入力: 画像アップロード用プレースホルダーボタン
    - ボタン: 次へ (skip: true)
- [x] **Step4**: 利用目的アンケート
    - 質問: 'ClueMapを利用する目的はなんですか？'
    - 入力: 複数の選択肢 (プレースホルダー)
    - ボタン: 次へ (skip: true)
- [x] **Step5**: 旅行スタイルアンケート
    - 質問: '知らない場所に行くとき、あなたはどっち？'
    - 入力: 複数の選択肢 (プレースホルダー)
    - ボタン: 完成 (skip: true) ※最後のステップは「次へ」ではなく「完成」

## フェーズ2: システム実装 (Logic & Data)
- [x] **初期データの仮作成**
    - `lib/features/auth/page_verify_phone_number.dart` のOTP検証（`verifyOTP`）成功直後に `ensureUserAndProfileInitializedAfterAuth()` を呼び出し、`public.users` と `public.profiles` を仮作成する。
- [x] **画面遷移のルーティング制御 (`lib/shared/page_router.dart`)**
    - `AppRoutes.createUser` (`/create-user`) を定義し、`authFlowPaths` に追加するか、ログイン必須だが未登録フローとして扱う。
    - `routerProvider` のリダイレクト処理 (`_redirect`) 内で、`authStatus == authenticated` の時に `profileProvider` （または `users` の `handle` の状態）をチェックし、`handle` が未設定または特定の一時文字列の場合に `/create-user` に強制リダイレクトさせる。
    - `page_create_user.dart` から `page_verify_phone_number.dart` に戻れないよう、GoRouter の `context.go()` などを活用。
- [ ] **`handle` 生成・重複チェックロジックの実装**
    - ユーザーがStep1で入力した `name` をベースに小文字・大文字の英数字のみで `handle` の候補を生成するヘルパー関数（例: `generateHandleFromName(String name)`）を作成する。
    - 生成した候補で `Supabase.instance.client.from('users').select('id').eq('handle', candidate).maybeSingle()` で重複チェックを行う。
    - 既存のものと重複していれば、末尾に乱数や連番を付与してリトライするループを実装する。
- [x] **画像の選択とトリミング (`image_picker` & `image_cropper` 等の活用)**
    - `image_picker` でカメラ/ギャラリーから画像を取得する。
    - 取得後、`image_cropper`（または同等のパッケージや自作UI）を呼び出し、「正円」でトリミングさせる。
    - カメラ起動時の不具合（アプリがキルされる等）に備え、一度 `page_create_user.dart` の状態を保持したまま遷移・復帰できるようにする。
- [x] **最終ステップ「完成」ボタン押下時の処理（一括保存）**
    - **ストレージアップロード**: 画像が設定されている場合、`Supabase.instance.client.storage.from('post_images')`（またはアバター用バケット）へアップロードし、公開URLかパスを取得する。
    - **DB更新**: 取得した画像パス、`name`、`birthdate` を **`finalize-onboarding` Edge Function** に渡し、サーバが `handle` を生成して **`public.users` を更新**（`profiles` は init 時の行・デフォルトで足りる想定。別要件があれば追記）。
    - **完了後の遷移**: Update 成功後、プロフィールキャッシュ (`profileProvider`) をリフレッシュし、`context.go(AppRoutes.home)` でホームへ遷移する。
    - ※ Step4, 5 の回答は現状保存先がないため、画面上の状態保持のみで保存処理はスキップしてよい。

## フェーズ3: UIを詰める (Polish UI)
- [x] `page_create_user.dart` 上部に、Cluemap的なインジケータ（アニメーション付き）を実装する
- [x] 全てのステップ完了・準備完了時に ✅ のアニメーションを追加する
- [x] 画像アップロード時の遷移UX改善（カメラ起動前に一度 `page_create_user.dart` に戻ってから遷移するなど）
- [x] Step1〜3 の入力フォームやボタンのUIを改善する
- [x] Step4〜5 のアンケート選択肢のUIを改善する
- [ ] （後日対応）ユーザーが後から `handle` を編集できるUIの設計・実装

## フェーズ4: Agentパーソナライズ (Future)
**⚠︎ここは、Agentのパーソナライズ機能が完了してから実施**
- [ ] Step4, 5の回答をAgentのプリファレンスに反映する
- [ ] アプリ言語をパーソナライズに設定する
