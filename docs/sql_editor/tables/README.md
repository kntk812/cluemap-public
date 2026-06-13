# `tables/` — テーブル別スナップショットとドラフト SQL

このディレクトリは **Supabase の現状（DDL / RLS / トリガー / 関数）をテーブル単位で把握するためのコンテキスト**です。  
[`index.md`](../index.md) の方針どおり、**単体の実行用 `.sql` ファイルをここに散在させることは避けます**。適用前の DDL / RLS / 関数などは **該当する `tables/<テーブル名>.md` 内に「ドラフト」「適用前」などのセクションとして** 記載し、適用後は本文のスナップショットを更新してください（実 DB の正は Supabase 側の履歴またはチームの migrations。旧 `docs/sql_editor/sql_editor_code/` は廃止）。

## 適用手順（SQL Editor）

1. **依存順を確認する**  
   各ドキュメント内のコメントのとおり、通常は **テーブル作成 → RLS 有効化 → ポリシー → 関数 → トリガー → `ALTER PUBLICATION`** の順です。
2. **Supabase Dashboard** → **SQL Editor** を開く。
3. 対象 SQL をコピーし、**必要ならセクションごとに**実行する（長いトランザクションは Editor の制限に注意）。
4. エラー時はロールバック方針（手動で逆順 DROP 等）を個別に決める。本番では **ステージングで先に検証**すること。

## 適用手順（CLI migrations へ取り込む場合）

1. 内容を `supabase/migrations/` の新しいマイグレーションファイルにコピーする（プロジェクトの命名規則に合わせる）。
2. ローカルで `supabase db reset` または対象環境へ `supabase db push` 等、チーム手順に従って適用する。

## Realtime（`supabase_realtime` publication）

`ALTER PUBLICATION ... ADD TABLE ...` は権限・プロジェクト設定により SQL Editor からのみ、または Dashboard の Realtime 設定と併用する場合があります。ドキュメント内に **Dashboard 手順の代替**が書いてあればそれに従ってください。

## Edge Functions（プッシュ送信など）の正本

**実装・デプロイの参照先（このリポジトリ外）:**

`/Users/kanataketakumori/workspace/cluemap_supabase/supabase/functions`

通知まわりの Edge Function を追加・変更する場合は上記ディレクトリを正とし、**本ディレクトリの SQL スナップショットだけでは完結しません**（SQL と関数は別デプロイ）。
