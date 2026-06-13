## Supabase SQL Editor（分割版）

`docs/chat_sql_editor.md` は肥大化して探しづらかったため、Supabase SQL Editor に貼るSQLを **Phase別ファイル**に分割しました。
このファイルは **入口（目次）** として残しています。

### 目次

- **Phase 1**（旧 `public.profiles` → `public.users` rename / handle導入 / ロールバック）
  - `docs/sql_editor/phase1_profiles_to_users.md`
- **Phase 2**（新 `public.profiles` / `public.relationship_tags` 作成）
  - `docs/sql_editor/phase2_profiles_counters.md`（counters + `profile_data` / FK: `public.users(id)`）
  - `docs/sql_editor/phase2_relationship_tags.md`（FK: `public.users(id)`）
  - `docs/sql_editor/phase2_rls_policies.md`（RLS/Policy: 最低限）
- **Flutter/Edge Functions 動作確認メモ**
  - `docs/sql_editor/flutter_validation.md`
- **分割ファイル一覧**
  - `docs/sql_editor/README.md`

### Note（よくある詰まり）

- Phase1 の rename 後、`public.users` 側に旧制約名（例: `profiles_pkey`）が残り、Phase2 で `profiles_pkey already exists` が出ることがあります。
  - `docs/sql_editor/phase2_profiles_counters.md` の Phase2-Task B には **制約名衝突の回避**を組み込み済みです。

---

以下は旧版の全文コピーです（互換のため残置）。今後は `docs/sql_editor/*` を参照してください。

```sql
-- =========================================================
-- Phase1-Task A: 事前チェック（read-only）
-- 目的:
--   1) public.profiles が存在し、想定カラムを持つことを確認
--   2) レコード件数と auth.users との FK 整合を確認
--   3) rename 前に public.profiles 依存オブジェクトを洗い出す
--   4) public.users の事前存在有無を確認（衝突予防）
--
-- 安全確認:
--   - このSQLは read-only（DDL/DMLなし）
--   - 条件不一致時は raise exception で停止
--
-- 実行後チェック:
--   - すべての SELECT 結果を保存（スクショ/ログ）
--   - exception が出ないこと
-- =========================================================

-- 1) 必須存在チェック + 必須カラムチェック
do $$
declare
  missing_columns text;
begin
  if to_regclass('public.profiles') is null then
    raise exception 'public.profiles が存在しません。Phase1 を開始できません。';
  end if;

  select string_agg(req.col, ', ' order by req.col)
    into missing_columns
  from (
    values
      ('id'),
      ('name'),
      ('icon'),
      ('birthdate'),
      ('created_at'),
      ('updated_at')
  ) as req(col)
  left join information_schema.columns c
    on c.table_schema = 'public'
   and c.table_name = 'profiles'
   and c.column_name = req.col
  where c.column_name is null;

  if missing_columns is not null then
    raise exception 'public.profiles の必須カラムが不足しています: %', missing_columns;
  end if;

  raise notice 'OK: public.profiles の存在と必須カラムを確認しました。';
end $$;

-- 2) public.users の事前存在確認（rename 先の衝突検出）
select
  to_regclass('public.users') as existing_users_table;

-- 3) profiles の件数
select
  count(*) as profiles_count
from public.profiles;

-- 4) auth.users との整合（孤児レコード検出）
select
  count(*) as orphan_profile_rows
from public.profiles p
left join auth.users au
  on au.id = p.id
where au.id is null;

-- 5) FK 定義確認（profiles.id -> auth.users.id）
select
  tc.constraint_name,
  tc.table_schema,
  tc.table_name,
  kcu.column_name,
  ccu.table_schema as referenced_table_schema,
  ccu.table_name as referenced_table_name,
  ccu.column_name as referenced_column_name
from information_schema.table_constraints tc
join information_schema.key_column_usage kcu
  on tc.constraint_name = kcu.constraint_name
 and tc.table_schema = kcu.table_schema
join information_schema.constraint_column_usage ccu
  on tc.constraint_name = ccu.constraint_name
 and tc.table_schema = ccu.table_schema
where tc.constraint_type = 'FOREIGN KEY'
  and tc.table_schema = 'public'
  and tc.table_name = 'profiles'
order by tc.constraint_name, kcu.ordinal_position;

-- 6) rename 影響調査: public.profiles 依存オブジェクト一覧
with target as (
  select c.oid as relid
  from pg_class c
  join pg_namespace n
    on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'profiles'
    and c.relkind in ('r', 'p')
)
select
  d.classid::regclass::text as dependency_catalog,
  d.objid,
  d.objsubid,
  d.deptype,
  case
    when d.classid = 'pg_rewrite'::regclass then (
      select format('%I.%I', n.nspname, c.relname)
      from pg_rewrite r
      join pg_class c on c.oid = r.ev_class
      join pg_namespace n on n.oid = c.relnamespace
      where r.oid = d.objid
    )
    when d.classid = 'pg_proc'::regclass then (
      select p.proname
      from pg_proc p
      where p.oid = d.objid
    )
    when d.classid = 'pg_trigger'::regclass then (
      select t.tgname
      from pg_trigger t
      where t.oid = d.objid
    )
    when d.classid = 'pg_policy'::regclass then (
      select pol.polname
      from pg_policy pol
      where pol.oid = d.objid
    )
    else null
  end as dependent_object_name
from pg_depend d
join target t
  on d.refobjid = t.relid
where d.deptype in ('n', 'a', 'i')
order by dependency_catalog, dependent_object_name nulls last, d.objid;
```

>>

| dependency_catalog | objid | objsubid | deptype | dependent_object_name        |
| ------------------ | ----- | -------- | ------- | ---------------------------- |
| pg_attrdef         | 17469 | 0        | a       | null                         |
| pg_attrdef         | 17470 | 0        | a       | null                         |
| pg_class           | 17471 | 0        | i       | null                         |
| pg_constraint      | 17474 | 0        | a       | null                         |
| pg_constraint      | 17475 | 0        | a       | null                         |
| pg_policy          | 17482 | 0        | a       | Users can insert own profile |
| pg_policy          | 17482 | 0        | n       | Users can insert own profile |
| pg_policy          | 17480 | 0        | a       | Users can read own profile   |
| pg_policy          | 17480 | 0        | n       | Users can read own profile   |
| pg_policy          | 17481 | 0        | n       | Users can update own profile |
| pg_policy          | 17481 | 0        | a       | Users can update own profile |
| pg_trigger         | 17484 | 0        | a       | set_profiles_updated_at      |
| pg_type            | 17468 | 0        | i       | null                         |

```sql
-- =========================================================
-- Phase1-Task B: public.profiles -> public.users rename + handle段階導入
-- 目的:
--   1) 既存 public.profiles を public.users に rename（データはそのまま）
--   2) public.users に handle（まず nullable）と profile_updated_at を追加
--   3) 既存行の handle を安全に自動生成して埋める（衝突しない決定的ルール）
--   4) handle に UNIQUE を付与し、検証後に NOT NULL を付与
--
-- 安全確認:
--   - begin/commit で囲う（途中で失敗したらロールバック）
--   - public.users が既にある場合は停止（rename 衝突防止）
--   - auth.users との孤児レコードがある場合は停止（FK整合）
--   - profiles に紐づくトリガー関数が 'public.profiles' を直接参照していないか検査
--
-- 実行後チェック:
--   - public.users の件数が rename 前と一致
--   - handle の NULL が 0、重複が 0
--   - handle 制約（UNIQUE / NOT NULL）が付与されている
-- =========================================================

begin;

-- 0) ガード: 必須前提の確認
do $$
declare
  orphan_count bigint;
  unsafe_trigger_func_count bigint;
begin
  if to_regclass('public.profiles') is null then
    raise exception 'public.profiles が存在しません。Phase1-Task A を確認してください。';
  end if;

  if to_regclass('public.users') is not null then
    raise exception 'public.users が既に存在します（rename 先が衝突）。意図を確認してください。';
  end if;

  select count(*)
    into orphan_count
  from public.profiles p
  left join auth.users au
    on au.id = p.id
  where au.id is null;

  if orphan_count <> 0 then
    raise exception 'auth.users に存在しない id を持つ public.profiles 行が % 件あります。先に修復してください。', orphan_count;
  end if;

  -- rename 後に壊れやすいケース: トリガー関数が 'public.profiles' を直接参照している
  -- （NEW/OLD を使う一般的な更新トリガーなら通常は問題にならない）
  select count(*)
    into unsafe_trigger_func_count
  from pg_trigger t
  join pg_class c
    on c.oid = t.tgrelid
  join pg_namespace n
    on n.oid = c.relnamespace
  join pg_proc p
    on p.oid = t.tgfoid
  where n.nspname = 'public'
    and c.relname = 'profiles'
    and t.tgisinternal = false
    and pg_get_functiondef(p.oid) ilike '%public.profiles%';

  if unsafe_trigger_func_count <> 0 then
    raise exception 'public.profiles に紐づくトリガー関数が public.profiles を直接参照しています（% 件）。rename 前に関数定義を見直してください。', unsafe_trigger_func_count;
  end if;
end $$;

-- 1) rename: public.profiles -> public.users
alter table public.profiles rename to users;

-- 2) カラム追加（段階導入）
-- handle: まず nullable（既存行を埋めてから NOT NULL を付与）
alter table public.users
  add column if not exists handle text;

alter table public.users
  add column if not exists profile_updated_at timestamp with time zone not null default now();

-- 3) handle を決定的に生成して埋める
-- 衝突回避のため UUID 全体を使う（u_ + 32桁 hex）
update public.users
set handle = 'u_' || replace(id::text, '-', '')
where handle is null;

-- 4) 事前検証（NULL/重複があるなら止める）
do $$
declare
  null_count bigint;
  dup_count bigint;
begin
  select count(*) into null_count
  from public.users
  where handle is null;

  if null_count <> 0 then
    raise exception 'handle が NULL の行が % 件残っています。制約付与前に修復してください。', null_count;
  end if;

  select count(*) into dup_count
  from (
    select handle
    from public.users
    group by handle
    having count(*) > 1
  ) d;

  if dup_count <> 0 then
    raise exception 'handle が重複しています（% 種類）。制約付与前に修復してください。', dup_count;
  end if;
end $$;

-- 5) UNIQUE 制約を付与（既にあれば何もしない）
do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where connamespace = 'public'::regnamespace
      and conrelid = 'public.users'::regclass
      and contype = 'u'
      and conname = 'users_handle_key'
  ) then
    alter table public.users
      add constraint users_handle_key unique (handle);
  end if;
end $$;

-- 6) NOT NULL を付与（既に NOT NULL なら何もしない）
do $$
begin
  if exists (
    select 1
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'users'
      and column_name = 'handle'
      and is_nullable = 'YES'
  ) then
    alter table public.users
      alter column handle set not null;
  end if;
end $$;

-- 7) 実行後チェック（結果確認用）
select
  count(*) as users_count,
  count(*) filter (where handle is null) as handle_null_count
from public.users;

select
  count(*) as duplicated_handle_kinds
from (
  select handle
  from public.users
  group by handle
  having count(*) > 1
) d;

select
  c.column_name,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'users'
  and c.column_name in ('handle', 'profile_updated_at')
order by c.column_name;

commit;
```

>>
| column_name        | is_nullable | column_default |
| ------------------ | ----------- | -------------- |
| handle             | NO          | null           |
| profile_updated_at | NO          | now()          |

---

## Phase1-Task C: Flutter側の追従（`profiles` → `users`）と挙動確認

このPhaseの狙いは、DB側で `public.profiles` を `public.users` に rename したあとも、Flutterアプリの「プロフィール表示/更新」がこれまで通り動くことを確認することです。

### 1) 参照箇所の確認（Flutter）

現状の Flutter 実装では、プロフィール取得は **`get-profile` Edge Function** 経由です（テーブルを `.from('profiles')` で直接参照していません）。

- `lib/features/auth/auth_provider.dart`
  - `profileProvider` が `functions.invoke('get-profile')` を呼び、結果を `Profile.fromJson(...)` でパースしてキャッシュします
- `lib/features/account/account_page.dart`
  - `profileProvider` の値を表示（タイトルなど）
- `lib/features/account/user/profile.dart`
  - `get-profile` のレスポンス（= id/name/icon/birthdate/created_at/updated_at）を表すモデル

### 2) rename後に壊れやすいポイント

DB rename を入れても Flutter側が壊れない条件は、**`get-profile` が参照するテーブル/SQLが rename後も正しく動き続けること**です。

- `get-profile` が `public.profiles` を直接参照している場合、DB rename 後に 404/500 になり得ます
- `get-profile` が `public.users` を参照するよう更新済み、または view / RPC で吸収しているなら Flutter 側の修正は最小で済みます

### 3) 動作確認手順（Flutter）

1. DBの Phase1-Task B 実行後、アプリを起動（dev flavor でOK）
2. 未ログイン時
   - Welcome へリダイレクトされること（画面遷移が壊れていない）
3. ログイン後（既存ユーザー）
   - `AccountPage` を開く
   - タイトルが `account_loading` → ユーザー名（または `account_title`）に遷移する
4. 端末ログ（debugPrint）を確認
   - `ProfileNotifier: get-profile error:` が出ないこと
5. ログアウト
   - `signOutAndClearCache()` 後に Welcome に戻る
6. アカウント削除（必要ならテストユーザーで）
   - `delete-user` が成功し、ログアウト→Welcome まで完了する

### 4) もし `get-profile` が落ちる場合の切り分け

- Supabase Logs / Edge Function Logs で `get-profile` のエラーを見る
- 典型例:
  - `relation "public.profiles" does not exist` → Edge Function の参照を `public.users` に更新が必要
  - RLS/Policy により SELECT が拒否される → Phase1/2 のRLS方針に合わせて見直しが必要

---

```sql
-- =========================================================
-- Phase1-Task D: 移行後チェック（rename後） + ロールバック（rename逆転）
--
-- 目的:
--   1) Phase1-Task B 実行後の public.users 状態を検証する（件数・FK整合・制約）
--   2) 問題があれば public.users -> public.profiles に戻せる SQL を用意する
--
-- 注意:
--   - ここでのロールバックは「Phase1-Task B で行った rename と列追加/制約追加」を元に戻す想定
--   - Phase2（新 public.profiles 作成）を実施した後は、別手順が必要です
-- =========================================================
```

```sql
-- =========================================================
-- Phase1-Task D1: 移行後チェック（read-only）
-- 目的:
--   - public.users が存在し、public.profiles が無い（= rename 済み）こと
--   - 件数が rename 前と同等であること（事前に控えた profiles_count と比較）
--   - auth.users との FK 整合が保たれていること
--   - handle の NULL/重複が無いこと、UNIQUE/NOT NULL が付与されていること
-- =========================================================

-- 0) 存在チェック（条件不一致なら停止）
do $$
begin
  if to_regclass('public.users') is null then
    raise exception 'public.users が存在しません。Phase1-Task B が未実行、または失敗しています。';
  end if;

  if to_regclass('public.profiles') is not null then
    raise exception 'public.profiles がまだ存在します（rename 未完了の可能性）。状況を確認してください。';
  end if;

  raise notice 'OK: public.users は存在し、public.profiles は存在しません（rename済み想定）。';
end $$;

-- 1) 件数（事前の profiles_count と比較）
select
  count(*) as users_count
from public.users;

-- 2) auth.users との整合（孤児レコード検出）
select
  count(*) as orphan_user_rows
from public.users u
left join auth.users au
  on au.id = u.id
where au.id is null;

-- 3) handle の健全性（NULL/重複）
select
  count(*) filter (where handle is null) as handle_null_count,
  count(*) as users_total
from public.users;

select
  count(*) as duplicated_handle_kinds
from (
  select handle
  from public.users
  group by handle
  having count(*) > 1
) d;

-- 4) handle 制約の有無（UNIQUE / NOT NULL）
select
  c.column_name,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'users'
  and c.column_name in ('handle', 'profile_updated_at')
order by c.column_name;

select
  conname as constraint_name,
  contype as constraint_type
from pg_constraint
where connamespace = 'public'::regnamespace
  and conrelid = 'public.users'::regclass
  and conname in ('users_handle_key')
order by conname;

-- 5) rename 影響調査: public.users 依存オブジェクト一覧（参考）
with target as (
  select c.oid as relid
  from pg_class c
  join pg_namespace n
    on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'users'
    and c.relkind in ('r', 'p')
)
select
  d.classid::regclass::text as dependency_catalog,
  d.objid,
  d.objsubid,
  d.deptype,
  case
    when d.classid = 'pg_proc'::regclass then (
      select p.proname
      from pg_proc p
      where p.oid = d.objid
    )
    when d.classid = 'pg_trigger'::regclass then (
      select t.tgname
      from pg_trigger t
      where t.oid = d.objid
    )
    when d.classid = 'pg_policy'::regclass then (
      select pol.polname
      from pg_policy pol
      where pol.oid = d.objid
    )
    else null
  end as dependent_object_name
from pg_depend d
join target t
  on d.refobjid = t.relid
where d.deptype in ('n', 'a', 'i')
order by dependency_catalog, dependent_object_name nulls last, d.objid;
```

>>
| dependency_catalog | objid | objsubid | deptype | dependent_object_name        |
| ------------------ | ----- | -------- | ------- | ---------------------------- |
| pg_attrdef         | 17469 | 0        | a       | null                         |
| pg_attrdef         | 17470 | 0        | a       | null                         |
| pg_attrdef         | 41068 | 0        | a       | null                         |
| pg_class           | 17471 | 0        | i       | null                         |
| pg_constraint      | 17474 | 0        | a       | null                         |
| pg_constraint      | 17475 | 0        | a       | null                         |
| pg_constraint      | 41070 | 0        | a       | null                         |
| pg_policy          | 17482 | 0        | a       | Users can insert own profile |
| pg_policy          | 17482 | 0        | n       | Users can insert own profile |
| pg_policy          | 17480 | 0        | a       | Users can read own profile   |
| pg_policy          | 17480 | 0        | n       | Users can read own profile   |
| pg_policy          | 17481 | 0        | n       | Users can update own profile |
| pg_policy          | 17481 | 0        | a       | Users can update own profile |
| pg_trigger         | 17484 | 0        | a       | set_profiles_updated_at      |
| pg_type            | 17468 | 0        | i       | null                         |

```sql
-- =========================================================
-- Phase1-Task D2: ロールバック（public.users -> public.profiles）
-- 目的:
--   - Phase1-Task B をやり直すために、rename を逆転して元の public.profiles に戻す
--
-- 安全確認:
--   - public.users が存在し、public.profiles が存在しない場合のみ実行（ガード）
--   - 追加した constraint / column を可能な範囲で元に戻す
--
-- 実行後チェック:
--   - public.profiles の件数確認
--   - public.users が消えている（= rename完了）こと
-- =========================================================

begin;

-- 0) ガード
do $$
begin
  if to_regclass('public.users') is null then
    raise exception 'public.users が存在しません。ロールバック対象がありません。';
  end if;

  if to_regclass('public.profiles') is not null then
    raise exception 'public.profiles が既に存在します（rename 先が衝突）。中断します。';
  end if;
end $$;

-- 1) Phase1-Task B で追加した制約を削除（存在すれば）
do $$
begin
  if exists (
    select 1
    from pg_constraint
    where connamespace = 'public'::regnamespace
      and conrelid = 'public.users'::regclass
      and conname = 'users_handle_key'
  ) then
    alter table public.users
      drop constraint users_handle_key;
  end if;
end $$;

-- 2) Phase1-Task B で追加したカラムを削除（存在すれば）
-- 旧 schema 互換を最大化したい場合は drop する（Edge Function が select * の場合でも旧形に戻る）
alter table public.users
  drop column if exists handle;

alter table public.users
  drop column if exists profile_updated_at;

-- 3) rename を逆転: public.users -> public.profiles
alter table public.users rename to profiles;

-- 4) 実行後チェック（同一トランザクション内）
select
  count(*) as profiles_count_after_rollback
from public.profiles;

select
  to_regclass('public.users') as users_table_after_rollback,
  to_regclass('public.profiles') as profiles_table_after_rollback;

commit;
```

>>
| users_table_after_rollback | profiles_table_after_rollback |
| -------------------------- | ----------------------------- |
| null                       | profiles                      |

```sql
-- =========================================================
-- Phase2-Task A: 事前チェック（read-only）
-- 目的:
--   - Phase2 を開始できる状態かを確認する
--     1) public.users が存在し、必要カラムが揃っている
--     2) 新しい public.profiles / public.relationship_tags が未作成である
--     3) auth.users との整合性（孤児がない）を確認する
--     4) users に紐づく RLS/Policy/Trigger を把握する（競合の早期検知）
--
-- 安全確認:
--   - このSQLは read-only（DDL/DMLなし）
--   - 条件不一致時は raise exception で停止
--
-- 実行後チェック:
--   - exception が出ないこと
--   - NOTICE/SELECT の結果を保存（スクショ/ログ）
-- =========================================================

-- 0) 存在チェック（Phase2 の前提）
do $$
begin
  if to_regclass('public.users') is null then
    raise exception 'public.users が存在しません。Phase1 の rename が未完了の可能性があります。';
  end if;

  -- Phase2 で作る予定のテーブル名が既に存在すると事故るので、先に止める
  if to_regclass('public.profiles') is not null then
    raise exception 'public.profiles が既に存在します。Phase2 を再実行しないでください（既存オブジェクトの用途を確認）。';
  end if;

  if to_regclass('public.relationship_tags') is not null then
    raise exception 'public.relationship_tags が既に存在します。Phase2 を再実行しないでください（既存オブジェクトの用途を確認）。';
  end if;

  raise notice 'OK: public.users は存在し、Phase2で新規作成する public.profiles / public.relationship_tags は未作成です。';
end $$;

-- 1) public.users の必須カラムチェック（Phase2 の前提）
do $$
declare
  missing_columns text;
begin
  select string_agg(req.col, ', ' order by req.col)
    into missing_columns
  from (
    values
      ('id'),
      ('name'),
      ('icon'),
      ('birthdate'),
      ('created_at'),
      ('updated_at'),
      ('handle'),
      ('profile_updated_at')
  ) as req(col)
  left join information_schema.columns c
    on c.table_schema = 'public'
   and c.table_name = 'users'
   and c.column_name = req.col
  where c.column_name is null;

  if missing_columns is not null then
    raise exception 'public.users の必須カラムが不足しています: %', missing_columns;
  end if;

  raise notice 'OK: public.users の必須カラムを確認しました。';
end $$;

-- 2) handle の制約状態（NOT NULL / UNIQUE）を確認
select
  c.column_name,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'users'
  and c.column_name in ('handle', 'profile_updated_at')
order by c.column_name;

select
  conname as constraint_name,
  contype as constraint_type
from pg_constraint
where connamespace = 'public'::regnamespace
  and conrelid = 'public.users'::regclass
  and conname in ('users_handle_key')
order by conname;

-- 3) データ健全性（NULL/重複/孤児）
select
  count(*) as users_count,
  count(*) filter (where handle is null) as handle_null_count
from public.users;

select
  count(*) as duplicated_handle_kinds
from (
  select handle
  from public.users
  group by handle
  having count(*) > 1
) d;

select
  count(*) as orphan_user_rows
from public.users u
left join auth.users au
  on au.id = u.id
where au.id is null;

-- 4) auth.users への FK の存在確認（users.id -> auth.users.id）
select
  tc.constraint_name,
  kcu.column_name,
  ccu.table_schema as referenced_table_schema,
  ccu.table_name as referenced_table_name,
  ccu.column_name as referenced_column_name
from information_schema.table_constraints tc
join information_schema.key_column_usage kcu
  on tc.constraint_name = kcu.constraint_name
 and tc.table_schema = kcu.table_schema
join information_schema.constraint_column_usage ccu
  on tc.constraint_name = ccu.constraint_name
 and tc.table_schema = ccu.table_schema
where tc.constraint_type = 'FOREIGN KEY'
  and tc.table_schema = 'public'
  and tc.table_name = 'users'
order by tc.constraint_name, kcu.ordinal_position;

-- 5) 競合把握: public.users の RLS 状態 / policy 一覧
select
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n
  on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname = 'users';

select
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
from pg_policies
where schemaname = 'public'
  and tablename = 'users'
order by policyname;

-- 6) 競合把握: public.users のトリガー一覧（Phase2 で追加する場合の衝突検知）
select
  t.tgname,
  t.tgenabled,
  p.proname as function_name
from pg_trigger t
join pg_proc p
  on p.oid = t.tgfoid
where t.tgrelid = 'public.users'::regclass
  and t.tgisinternal = false
order by t.tgname;
```

```sql
-- =========================================================
-- Phase2-Task B: 新 public.profiles（集計＋profile_data）作成
-- 目的:
--   - docs/task/01-profile.md の定義に従い、新しい public.profiles を作成する
--   - public.users(id) を参照する FK を張る（users 側に基本プロフィール情報がある前提）
--
-- 安全確認:
--   - begin/commit で囲う（途中で失敗したらロールバック）
--   - public.users が存在しない場合は停止
--   - public.profiles が既に存在する場合は停止（上書きしない）
--
-- 実行後チェック:
--   - public.profiles が作成され、想定カラム/制約が入っていること
-- =========================================================

begin;

-- 0) ガード
do $$
begin
  if to_regclass('public.users') is null then
    raise exception 'public.users が存在しません。Phase1（profiles->users rename）が未完了の可能性があります。';
  end if;

  if to_regclass('public.profiles') is not null then
    raise exception 'public.profiles が既に存在します。Phase2-Task B は再実行しないでください。';
  end if;
end $$;

-- 0.1) 制約名の衝突回避
-- Phase1 で public.profiles -> public.users に rename しても、制約名（profiles_pkey など）は自動では変わりません。
-- Postgres では「同一スキーマ内の制約名」は一意なので、新 public.profiles を作る前に旧制約名を users_* に退避します。
do $$
begin
  if exists (
    select 1
    from pg_constraint
    where connamespace = 'public'::regnamespace
      and conrelid = 'public.users'::regclass
      and conname = 'profiles_pkey'
  ) then
    alter table public.users rename constraint profiles_pkey to users_pkey;
  end if;

  if exists (
    select 1
    from pg_constraint
    where connamespace = 'public'::regnamespace
      and conrelid = 'public.users'::regclass
      and conname = 'profiles_id_fkey'
  ) then
    alter table public.users rename constraint profiles_id_fkey to users_id_fkey;
  end if;
end $$;

-- 1) テーブル作成（docs/task/01-profile.md 準拠）
create table public.profiles (
  id uuid not null,
  posts_count integer not null default 0,
  meets_count integer not null default 0,
  followers_count integer not null default 0,
  profile_data jsonb not null default '{}'::jsonb,
  constraint profiles_pkey primary key (id),
  constraint profiles_id_fkey foreign key (id) references public.users(id)
);

-- 2) 実行後チェック（同一トランザクション内で確認）
select
  to_regclass('public.profiles') as created_profiles_table;

select
  c.column_name,
  c.data_type,
  c.is_nullable,
  c.column_default
from information_schema.columns c
where c.table_schema = 'public'
  and c.table_name = 'profiles'
order by c.ordinal_position;

select
  tc.constraint_name,
  tc.constraint_type,
  kcu.column_name,
  ccu.table_schema as referenced_table_schema,
  ccu.table_name as referenced_table_name,
  ccu.column_name as referenced_column_name
from information_schema.table_constraints tc
left join information_schema.key_column_usage kcu
  on tc.constraint_name = kcu.constraint_name
 and tc.table_schema = kcu.table_schema
left join information_schema.constraint_column_usage ccu
  on tc.constraint_name = ccu.constraint_name
 and tc.table_schema = ccu.table_schema
where tc.table_schema = 'public'
  and tc.table_name = 'profiles'
order by tc.constraint_type, tc.constraint_name, kcu.ordinal_position;

commit;
```