- 04 Chat 機能 （User同士のchat）
**方針**
私は、LINEのようなリアルタイム性と、Discordのような機能性を持ったチャットのサーバー構造を設計したいです。

chatは、 @docs/task.md:84-103 で explorerのようにchatを整理することができます。
@docs/task.md:85 @docs/task.md:96 に対応した、 @docs/task.md:107 @docs/task.md:119 にメッセージ、チャンネルが含まれています。

GroupChatは少し複雑です。GroupChat内には、@docs/task.md:129-135 があります。デフォルトはメインchannelです。さらに、@docs/task.md:146-155 には、replies(スレッドと呼ばれるものがあります。)
つまり、深い階層になります。


**supabase**

- **A. システム（データ・パイプライン・永続化）**
- [x] 下記の方針でテーブル・RLS・Realtime・トリガーを定義する（SQL は SQL Editor / migration で別途）。
- **表示データとDBの役割分担**
    - ファイル構成にある `ChatListItem` / `Chat` の `name` / `tags` / `icon` は **Account 側の `public.users` / `public.profiles` 等から取得**し、チャット用テーブルには **重複保存しない**方針でよい（一覧はビュー or アプリで JOIN / バッチ合成）。
    - 一覧用の `ChatListItem.updatedAt` / `lastMessage` は **UI モデル**であり、**正本は `chat_messages`**（会話ごとの最新行をクエリ・RPC・ビューで取る、またはデバイスキャッシュで補完）。`chat_conversations` に `last_message_*` 列を持たせ **毎メッセージ UPDATE する非正規化は採用しない**（書き増幅・トリガー複雑化を避ける）。スケールで一覧取得がボトルネックになった段階で、ビュー・バッチ・キャッシュ列などを別タスクで検討する。プロフィール本体は Account を正とする。
- **`Chat` の `id` と `userId`（ファイル構成の `Chat` クラス）**
    - **永続キーは `conversation_id`（uuid）に統一**する。1対1 DM では `userId` 列を持たず、**相手は `chat_members` から「自分以外の user_id」で解決**する（表示用の相手プロフィールは `users` を参照）。
    - クライアントの `ChatListItem.id` は基本的に **`conversation_id` と同一**でよい。

    ```sql
    -- 会話（DM / グループ共通のコンテナ）
    CREATE TABLE public.chat_conversations (
      id uuid NOT NULL DEFAULT gen_random_uuid(),
      kind text NOT NULL CHECK (kind IN ('dm', 'group')),
      name text,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now(),
      dm_user_low uuid REFERENCES public.users(id) ON DELETE CASCADE,
      dm_user_high uuid REFERENCES public.users(id) ON DELETE CASCADE,
      CONSTRAINT chat_conversations_pkey PRIMARY KEY (id),
      CONSTRAINT chat_conversations_dm_pair_chk CHECK (
        (kind = 'dm' AND dm_user_low IS NOT NULL AND dm_user_high IS NOT NULL AND dm_user_low < dm_user_high)
        OR (kind = 'group' AND dm_user_low IS NULL AND dm_user_high IS NULL)
      )
    );

    CREATE UNIQUE INDEX chat_conversations_dm_users_unique
      ON public.chat_conversations (dm_user_low, dm_user_high) WHERE kind = 'dm';

    -- 会話メンバー（DM でも2行）
    CREATE TABLE public.chat_members (
      conversation_id uuid NOT NULL REFERENCES public.chat_conversations(id) ON DELETE CASCADE,
      user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
      joined_at timestamptz NOT NULL DEFAULT now(),
      role text,
      CONSTRAINT chat_members_pkey PRIMARY KEY (conversation_id, user_id)
    );

    -- Explorer 用フォルダ（ユーザーごとのツリー）
    CREATE TABLE public.chat_folders (
      id uuid NOT NULL DEFAULT gen_random_uuid(),
      owner_user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
      parent_folder_id uuid REFERENCES public.chat_folders(id) ON DELETE CASCADE,
      name text NOT NULL,
      sort_order integer NOT NULL DEFAULT 0,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now(),
      CONSTRAINT chat_folders_pkey PRIMARY KEY (id)
    );

    -- フォルダ内の並び（会話への参照）
    CREATE TABLE public.chat_folder_items (
      id uuid NOT NULL DEFAULT gen_random_uuid(),
      folder_id uuid NOT NULL REFERENCES public.chat_folders(id) ON DELETE CASCADE,
      conversation_id uuid NOT NULL REFERENCES public.chat_conversations(id) ON DELETE CASCADE,
      sort_order integer NOT NULL DEFAULT 0,
      created_at timestamptz NOT NULL DEFAULT now(),
      CONSTRAINT chat_folder_items_pkey PRIMARY KEY (id),
      CONSTRAINT chat_folder_items_folder_conversation_key UNIQUE (folder_id, conversation_id)
    );

    -- グループ内チャンネル（DM では使わない）
    CREATE TABLE public.chat_channels (
      id uuid NOT NULL DEFAULT gen_random_uuid(),
      conversation_id uuid NOT NULL REFERENCES public.chat_conversations(id) ON DELETE CASCADE,
      name text NOT NULL,
      is_default boolean NOT NULL DEFAULT false,
      sort_order integer NOT NULL DEFAULT 0,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now(),
      CONSTRAINT chat_channels_pkey PRIMARY KEY (id)
    );

    -- メッセージ（DM は channel_id NULL、スレッドは parent_message_id）
    CREATE TABLE public.chat_messages (
      id uuid NOT NULL DEFAULT gen_random_uuid(),
      conversation_id uuid NOT NULL REFERENCES public.chat_conversations(id) ON DELETE CASCADE,
      channel_id uuid REFERENCES public.chat_channels(id) ON DELETE CASCADE,
      parent_message_id uuid REFERENCES public.chat_messages(id) ON DELETE CASCADE,
      sender_id uuid NOT NULL REFERENCES public.users(id),
      content jsonb NOT NULL DEFAULT '{}'::jsonb,
      scheduled_at timestamptz,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now(),
      CONSTRAINT chat_messages_pkey PRIMARY KEY (id)
    );

    CREATE INDEX chat_messages_conversation_created_idx
      ON public.chat_messages (conversation_id, created_at DESC);
    CREATE INDEX chat_messages_thread_idx
      ON public.chat_messages (conversation_id, parent_message_id, created_at);

    -- 既読（GroupMessage の Map<userId, bool> を正規化）
    CREATE TABLE public.chat_message_reads (
      message_id uuid NOT NULL REFERENCES public.chat_messages(id) ON DELETE CASCADE,
      user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
      read_at timestamptz NOT NULL DEFAULT now(),
      CONSTRAINT chat_message_reads_pkey PRIMARY KEY (message_id, user_id)
    );
    ```

- **Realtime（Supabase）**
    - 購読の主対象は `chat_messages`（INSERT / UPDATE / DELETE）。一覧のプレビュー・並びは **最新メッセージ行**から解決するため、原則 **`chat_messages` の購読＋再クエリ**で同期する（`chat_conversations` をメッセージのたびに UPDATE しない）。会話の属性変更（`name` など）だけ `chat_conversations` を購読するのは任意。
    - `chat_members` / `chat_folder_items` は必要に応じて追加（メンバー変更・フォルダ整理の即時反映用）。
    - 運用: Dashboard の Database → Replication（または該当UI）で上記テーブルを Realtime に追加。RLS は SELECT が本人に許可される行だけ届くようにする（ポリシーは別途）。

- **DBトリガー（方針のみ・SQLは別途）**
    - [x] `public.chat_conversations` に trigger: INSERT/UPDATE 時に `updated_at = now()`。
    - [x] `public.chat_messages` に trigger: INSERT/UPDATE 時に `updated_at = now()`。
    - [ ] `public.chat_folders` / `public.chat_channels`: INSERT/UPDATE 時に `updated_at = now()`。
    - [ ] 一覧用の集計が必要になった場合は **読み取りパス**（ビュー・RPC 等）でまとめるか、**キャッシュ列を後付け**するかを別タスクで統一する（現方針では `chat_conversations` に `last_message_*` は置かない）。

**ファイル構成**
- class/
- [ ] class_chat.dart 
abstract class ChatListItem {
    - [ ] <String> get id;
    - [ ] <String> get name;
    - [ ] List<String> get tags;
    - [ ] <MultiImageFile> get icon;
    - [ ] <DateTime> get updatedAt;
    - [ ] <String> get lastMessage;
}

（`updatedAt` / `lastMessage` は会話テーブルに持たず、会話ごとの最新 `chat_messages` または端末キャッシュから一覧用に合成する。）

// フォルダー分けをすることが可能
class ChatFolder extends ChatListItem {
    @override
    - <String> id;
    - <String> name;
    - List<String> get tags;
    - <MultiImageFile> icon;
    - <String> lastMessage;
    - <DateTime> updatedAt;
    - List<ChatListItem> chatlist;
}

class Chat extends ChatListItem {
    @override
    - <String> id;
    - <String> name;
    - List<String> get tags;
    - <MultiImageFile> icon;
    - <String> lastMessage;
    - <DateTime> updatedAt;
    - <String> userId;
    - List<Message> messages;
}

class GroupChat extends ChatListItem {
    @override
    - <String> id;
    - <String> name;
    - List<String> get tags;
    - <MultiImageFile> icon;
    - <String> lastMessage;
    - <DateTime> updatedAt;
    - List<String> members;
    - List<Channel> channels;
}

class Channel {
    @override
    - <String> id;
    - <String> name;
    - List<String> members;
    - List<GroupMessage> messages;
}

- class_message.dart 
class Message {
    - <String> id;
    - <String> userId;
    - <DateTime> updatedAt;
    - <bool> read;
    - Map<String, String> content;
}

class GroupMessage {
    - <String> id;
    - <String> userId;
    - <DateTime> updatedAt;
    <!-- 予約時間（ScheduledAt） -->
    - Map<String, String> content;
    <!-- String：userId -->
    - Map<String, bool> read;
    - List<GroupMessage> replies;
}
- component/
- overlay_chat_search_results.dart
chat_list/
    - page_chat_list.dart (`lib/features/chat/chat_list_page.dart`)
    - widget_chat_list_item.dart
chat/
    <!-- ヘッダーにタブ -->
    - page_chat.dart
    - page_chat_setting.dart
    - widget_chat_message.dart
    <!-- scheme/component/input_area/を参考にする。 -->
    chat_input_area/
        - chat_input_area.dart
        <!-- Agentも開ける。-->
        - chat_modal.dart
        - sheet_chat_input_config.dart
- operation/
    <!-- 初期化：サーバーからメッセージ受信・デバイス保存 -->
    - chat_initializer.dart
    <!-- データ取得・送信・既読・reply -->
    - chat_message.dart
    <!-- グループチャットでチャンネル作成 -->
    - chat_channel.dart
    <!-- ChatFolder作成 -->
    - chat_list.dart
    <!--大量のメッセージから、検索された単語を見つける。-->
    - chat_search.dart
    <!-- Function Callingの窓口 -->
    - chat_chat_operation_for_agent.dart
**A. システム（データ・パイプライン・永続化）＋簡易UI（先に「動く」）**

**エージェント向けタスクの切り方（共通）**
- **1タスク＝1目的**。触るのはその目的に必要なファイルに限定し、**ルーティング・認証・テーマ・他機能の operation を無関係に変更しない**。
- **受け入れ**: `flutter analyze` が通る／該当画面が起動する／既存タブ遷移が壊れない（変更する場合は同じPR内で理由を明記）。
- 下の `[ ]` は **そのままプロンプトに貼れる粒度**（曖昧な「チャットを作る」は書かない）。

**A-1. Supabase（スキーマ・RLS・Realtime・トリガー）**
    - [x] Chat 最小スキーマ: `public.chat_conversations` / `public.chat_members` / `public.chat_messages` を migration で作成（本文の Chat 節の SQL に準拠）。このタスクでは `chat_folders` / `chat_channels` / `chat_message_reads` は作らない（後続タスクで追加）。
    - [x] RLS: メッセージは「会話メンバーのみ SELECT」「送信者のみ INSERT」など、最小ポリシーに限定。ポリシー全文は migration に残す。
    - [x] Realtime: `chat_messages` を publication に追加。クライアントは INSERT を購読できる状態まで（購読コードは A-2）。
    - [x] トリガー（最小）: `updated_at`（会話・メッセージ）＋任意で `chat_messages` INSERT 時に `chat_conversations.last_message_*` を更新。定義は `docs/sql_editor/tables/chat_*.md` と Supabase 適用履歴を参照（旧 `sql_editor_code/pending/` は廃止）。

**A-2. Flutter 簡易UI（1対1・単一チャンネル想定。モックアップの「詰め」は B）**
    - [x] `chat_list_page.dart`（一覧のみ）: `ListView` で会話一覧を表示。データは Supabase から `chat_conversations` を取得し、**各行の最終更新・プレビューは `chat_messages` の最新行**（会話 ID 単位のサブクエリ・RPC・別エンドポイント等）から組み立てる（まだフォルダなし）。`Theme` / `AppLocalizations` に従う。一覧行 UI は **B-1** で `widget_chat_list_item.dart` に抽出済み。
    - [x] `page_chat.dart`（送受信の縦並びのみ）: 単一会話 ID を引数で受け取り、`chat_messages` を時系列表示。テキスト送信で INSERT のみ（画像・引用・スレッド・既読表示はしない）。入力欄＋送信は既存の入力コンポーネントに寄せずともよいが、新規はこのページ配下に閉じる。
    - [x] Realtime 接続: `page_chat.dart` で `chat_messages` の INSERT を購読し、一覧へ追記。未読数・バッジ・バックグラウンド通知はしない。
    - [x] 一覧 ↔ チャット遷移: `chat_list_page` から `page_chat` へ `conversation_id` を渡して開ける。他タブ（ホーム等）の挙動は変えない。
    - [x] デバイス保存（任意・後回し可）: オフライン閲覧や再送キューが必要になった時点で別タスク。A では「方針だけ決め、実装しない」でもよい（例: 将来 `drift` / `hive` のどちらかは `pubspec` 方針に合わせる）。現時点の実装範囲は **オフライン閲覧まで**（ローカルキャッシュ + 再同期）で、再送キューは未対応。

**B. UI（システムが安定してから・モックアップに寄せて詰める）**

**B-1 のタスクも A と同じく 1件ずつ。** 先に **A-1〜A-2 が完了し、送受信・Realtime が安定**してから着手。
    - [x] `widget_chat_list_item.dart` に抽出: 一覧行をテーマ準拠の1コンポーネントにし、`chat_list_page` を薄くする（見た目はモックのトーク一覧に近づける）。
    - [x] 未読バッジ・日付表示: `chat_members` の `last_read_at`（または同等）と **当該会話の最新 `chat_messages.created_at`**（未読数はメッセージ列との比較・集計）を使い、未読数・日付を表示（ロジックは `operation/chat_message.dart` 等に閉じる）。
    - [x] `chat_folders` / `chat_folder_items` + Explorer UI: フォルダ作成・会話のドラッグ／並び替えは別タスクに分割してよい（まずはフォルダ表示と会話の紐付けのみ）。
    - [x] 個人チャット（DM）の表示: 相手の `name` / `icon` は `public.users` から取得（Chat 節の方針）。一覧行の表示名が相手名になるようデータ取得層のみ変更（UI は既存リストを流用）。
    - [x] グループチャット: `kind = group` の会話、`name`・メンバー数表示（`GroupA (10)` 相当）。
    - [x] グループ＋チャンネルタブ: `chat_channels` とヘッダータブ（トーク／投稿／#チャンネル…）。投稿タブの中身はプレースホルダでよい。
    - [x] スレッド（返信）: `parent_message_id` を使い、「○件の返信」・スレッド画面（モックの「CLUEMAP • 返信」）をチャット画面から分離したルートで追加。
    - [x] 既読人数・引用: `chat_message_reads` または集計カラムを追加してから「既読n」と引用プレビュー（別タスクに分けてよい）。

**C. 追加機能(後回し可)**
**idea** Zenlyのようにリアルタイムでの位置情報共有は、指定した人と(1時間, 3時間, 24時間, custom)のみ

**C-1 ユーザー同士の位置情報共有機能**
- [ ] supabaseに、`user_locations`（および共有セッション用の列・RLS）を作成。共有の正本は **「誰が・誰に・いつまで」** を表す行（下記 `expires_at` / `status`）とし、位置はその行に紐づけて更新する。

```sql
-- 認証ユーザーのみ。RLS は別途（共有者・被共有者のみ SELECT 等）。
-- 共有セッションと最新位置を1行で持つ例（設計は migration で確定してよい）。
CREATE TABLE public.user_locations (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    target_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    lat double precision NOT NULL,
    lng double precision NOT NULL,
    geom USER-DEFINED DEFAULT (st_setsrid(st_makepoint(lng, lat), 4326))::geography,
    -- 共有開始・終了（アプリ終了後もサーバー側で無効化するため必須）
    started_at timestamptz NOT NULL DEFAULT now(),
    expires_at timestamptz NOT NULL,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'ended', 'revoked')),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT user_locations_pkey PRIMARY KEY (id),
    CONSTRAINT user_locations_user_target_session_key UNIQUE (user_id, target_id, started_at)
);

CREATE INDEX user_locations_target_expires_idx
  ON public.user_locations (target_id, expires_at) WHERE status = 'active';
```

- [ ] target_user に「位置を共有する」Icon + text button を追加。
- [ ] button を押すと modal（1時間 / 3時間 / 24時間 / custom）。確定で **共有セッション行を INSERT**（`expires_at` をセット）。
- [ ] **共有開始を相手に伝える**（複数併用可・優先度はプロダクトで決定）
    - [ ] **プッシュ通知**（`user_push_tokens` + Edge Function）：タイトル例「○○が位置共有を開始」「地図で見る」→ ディープリンクで該当 Map / 共有画面へ。
    - [ ] **アプリ内**: Realtime で `user_locations`（または共有専用ビュー）の INSERT を `target_id` 側が購読し、トースト／バナー／チャット上のシステム行で表示（チャット必須ではない）。
    - [ ] （任意）**既存 DM** がある場合は `chat_messages` に `content.type = location_share_invite` 相当を1件（本文は正本を `user_locations.id` に参照）。
- [ ] **共有が終了するまでの工程（アプリを閉じてもサーバーで無効化できるようにする）**
    1. **開始**: 共有者が期間を選び、`user_locations` に `status = active`・`expires_at` を書き込む。
    2. **相手への通知**: 上記「共有開始を伝える」のいずれかで `target_id` に届ける。
    3. **位置更新**: 共有者デバイスが **distanceFilter**（例: 10m）＋ **時間間隔**で lat/lng を更新（電池対策）。フォアグラウンド／バックグラウンド方針は OS 制約に合わせて別タスクで明記。
    4. **受信側表示**: `target_id` は Realtime またはポーリングで **有効行のみ**（`status = active` かつ `now() < expires_at`）を読み、Map 上に相手 icon を表示。
    5. **アプリを途中で閉じた場合**: 共有者側は OS が許す範囲でバックグラウンド更新を継続。**終了時刻は常に `expires_at` に従う**（受信側は期限切れ行を表示しない／RLS で読めなくしてもよい）。
    6. **終了**: ① 期限到達（**DB の scheduled job / Edge の定期処理**で `status = ended` に更新、または SELECT 時に期限外を無効扱い）② 共有者が明示停止（`status = revoked`）③ 片方ブロック等のポリシーに応じた無効化。
    7. **後片付け**: 終了後はマップから消し、必要なら相手に「共有が終了」プッシュまたはアプリ内表示（任意）。
- [ ] 常に送信すると電池を激しく消耗するため、**distanceFilter**（例：10m 動いたら更新）と **最小送信間隔**を設定する。
- [ ] Map 上に相手の位置を表示する（相手は `users.icon` 等）。
- [ ] 位置の購読: Realtime または **3〜5 秒程度の throttle** 付き Stream（バッテリー・帯域対策）。
- [ ] バックグラウンドでも取得し続ける（iOS/Android の権限・バックグラウンドモードは別チェックリスト化）。
- [ ] Mapbox でスムーズな移動アニメーション。

