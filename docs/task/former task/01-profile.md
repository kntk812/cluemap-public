- 01 Update Profile System
    - [x] profiles tableをusersにrename（DB: 完了）
    - [x] flutter内のprofilesロジックを修正（DB追従: 完了）
    - [x] edge functionsのrofilesロジックを修正（DB追従: 完了）
    - [x] 新たに、profiles, tagsを定義（DB: users/profiles/relationship_tags 作成 + RLS + trigger）
    ```sql
    -- 閲覧可能。認証ユーザーのみupdate可能。削除・作成は、function callingのみ可能。
    CREATE TABLE public.users (
      id uuid NOT NULL,
      -- SNSの @ID（UIでは先頭に @ を付ける。DBには @ なし。既存のSNSと違い、全角文字OK）
      handle text NOT NULL,
      name text,
      icon text,
      birthdate date,
      created_at timestamp with time zone NOT NULL DEFAULT now(),
      updated_at timestamp with time zone NOT NULL DEFAULT now(),
      profile_updated_at timestamp with time zone NOT NULL DEFAULT now(),
      CONSTRAINT users_pkey PRIMARY KEY (id),
      CONSTRAINT users_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id),
      CONSTRAINT users_username_key UNIQUE (handle)
    );

    -- 閲覧・updateのみ可能。削除・作成は、function callingのみ可能。usersを作成する時に作成。
    CREATE TABLE public.profiles (
      id uuid NOT NULL,
      posts_count integer NOT NULL DEFAULT 0,
      -- 出会った人の数
      meets_count integer NOT NULL DEFAULT 0,
      followers_count integer NOT NULL DEFAULT 0,
      -- AIが読み取りやすいように json 形式
      -- 最大3階層: [カードKey] -> [項目Key] -> { val, type, ...meta }
      -- 例（カードはユーザー入力に応じて自動生成。深くしすぎない）:
      -- {
      --   "basics": {
      --     "display_name": { "val": "タクト", "type": "who", "source": "user" },
      --     "age": { "val": 21, "type": "how_many", "source": "derived" },
      --     "gender": { "val": "female", "type": "what", "source": "user", "visibility": "public" },
      --     "height_cm": { "val": 160, "type": "how_many", "source": "user", "visibility": "public" },
      --     "bio": { "val": "カフェ巡りが好き。自然な出会いがほしい。", "type": "why", "source": "user", "visibility": "public" },
      --     "languages": { "val": ["ja", "en"], "type": "what", "source": "user" }
      --   },
      --   "social_proof": {
      --     "followers": { "val": 120, "type": "how_many", "source": "system" },
      --     "meets": { "val": 8, "type": "how_many", "source": "system" }
      --   },
      --   "lifestyle": {
      --     "pets": { "val": "cat", "type": "what", "source": "user" },
      --     "exercise": { "val": "週1〜2回", "type": "how_often", "source": "user" },
      --     "smoking": { "val": "no", "type": "how_often", "source": "user" },
      --     "alcohol": { "val": "social", "type": "how_often", "source": "user" }
      --   },
      --   "communication": {
      --     "style": { "val": ["メッセージが好き", "通話はたまに"], "type": "how", "source": "user" },
      --     "love_language": { "val": ["スキンシップ", "言葉"], "type": "how", "source": "user" }
      --   },
      --   "identity": {
      --     "mbti": { "val": "ENFP", "type": "what", "source": "user" },
      --     "zodiac": { "val": "Aries", "type": "what", "source": "user" },
      --     "education": { "val": "university", "type": "what", "source": "user" }
      --   },
      --   "favorites": {
      --     "music": { "val": { "provider": "spotify", "items": ["YOASOBI", "Vaundy"] }, "type": "what", "source": "link" },
      --     "movies": { "val": { "provider": "tmdb", "items": ["La La Land"] }, "type": "what", "source": "user" }
      --   }
      -- }
      profile_data jsonb NOT NULL DEFAULT '{}'::jsonb,
      CONSTRAINT profiles_pkey PRIMARY KEY (id),
      CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES public.users(id)
    );

    -- 閲覧可能。作成・Update・削除のみ認証ユーザー
    CREATE TABLE public.relationship_tags (
      id uuid NOT NULL,
      target_id uuid NOT NULL,
      tag text NOT NULL,
      created_at timestamp with time zone NOT NULL DEFAULT now(),
      updated_at timestamp with time zone NOT NULL DEFAULT now(),
      CONSTRAINT relationship_tags_pkey PRIMARY KEY (id, target_id, tag),
      CONSTRAINT relationship_tags_id_fkey FOREIGN KEY (id) REFERENCES public.users(id),
      CONSTRAINT relationship_tags_target_id_fkey FOREIGN KEY (target_id) REFERENCES public.users(id),
      CONSTRAINT relationship_tags_no_self_check CHECK (id <> target_id)
    );

    ```
    - [x] **DBトリガー（方針のみ・SQLは別途）**
        - [x] `public.users` に triggerを設定
            - [x] INSERT / UPDATE 時に `updated_at` を `now()` にする（アカウント基本情報の最終更新時刻）。
        - [x] `public.profiles` に triggerを設定
            - [x] INSERT / UPDATE 時に、同一 `id` の `public.users.profile_updated_at` を `now()` にする
              ※ 一覧で `users` だけ取ったときに「プロフィール詳細を再取得すべきか」の判定用）。
            - [x] `posts_count` / `meets_count` / `followers_count` 自動集計は別タスクへ移動（posts/relationship_tags 等の「元データ」側トリガーに寄せて安全に導入）
        - [x] `public.relationship_tags` に triggerを設定
            - [x] INSERT / UPDATE 時に `updated_at` を `now()` にする。
            - [x] `#フォロー`（またはフォロー扱いのタグ）連動は別タスクへ移動（タグ仕様確定後に実装）
            - [x] 相互タグ一致（mutual）イベント更新は別タスクへ移動（通知ロジック確定後に実装）

    - [x] **RLS / Policy**
        - [x] `users/profiles/relationship_tags`: RLS enabled
        - [x] select: `{public}` / update: `{authenticated}` で本人のみ
        - [x] relationship_tags: insert/update/delete は本人のみ

    - [x] **Flutter（DB追従）**（完了）
        - [x] `profiles`（旧: name/icon/birthdate）参照を `users` に置き換え
        - [x] `profiles`（新: counters + profile_data）取得・更新フローを追加（必要画面のみ）
        - [x] `relationship_tags` 参照/更新箇所があれば新スキーマに合わせる
        - [x] 起動時のプロフィール取得を二重にしない（既存の provider/router を整理）

    - [x] **Edge Functions（DB追従）**（完了）
        - [x] 旧 `public.profiles` 前提の処理を `public.users` + `public.profiles` に分割して追従
        - [x] 「作成/削除は function calling」の方針に合わせ、必要な RPC / Edge を整理（insert/delete を直叩きしない）

    - [x] **Account Page** は `docs/task/03-account.md` に移動

    - [ ] **残タスク（初回登録フロー）**: `docs/task/02-auth.md` を参照（`users.handle` 確定、`profiles` 行作成など）

