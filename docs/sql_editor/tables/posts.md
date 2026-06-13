## `public.posts` (context snapshot)

### DDL (from `docs/sql_editor.md`)

```sql
create table public.posts (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null,
  content text,
  post_type text not null default 'text'::text,
  tags text[] default '{}'::text[],
  post_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  rated_star double precision,
  title text,
  reaction_count integer not null default 0,
  comment_count integer not null default 0,
  constraint posts_pkey primary key (id),
  constraint posts_user_id_fkey foreign key (user_id) references auth.users(id)
);

create table public.post_reactions (
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  reaction_type text not null default 'like',
  created_at timestamp with time zone default now(),
  constraint post_reactions_pkey primary key (post_id, user_id)
);

create table public.post_comments (
  id uuid not null default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  content text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint post_comments_pkey primary key (id)
);

```

### Triggers / Functions (from `docs/sql_editor.md`)

- `trg_handle_posts_defaults` → `public.handle_posts_defaults()` (BEFORE INSERT OR UPDATE)
  - ensures id/user_id/post_at defaults and sets updated_at
- `trg_handle_posts_rated_star_update` → `public.handle_posts_rated_star_update()` (AFTER UPDATE when rated_star changed)
  - updates `place_monthly_posts` and `place_infos`
- `on_post_reaction_change` → `public.update_post_reaction_count()` (AFTER INSERT OR DELETE on `post_reactions`)
  - increments/decrements `posts.reaction_count`
- `on_post_comment_change` → `public.update_post_comment_count()` (AFTER INSERT OR DELETE on `post_comments`)
  - increments/decrements `posts.comment_count`

### Function definitions (current snapshot)

```sql
create or replace function public.update_post_reaction_count()
returns trigger
language plpgsql
security definer
as $$
begin
  if (tg_op = 'INSERT') then
    update public.posts set reaction_count = reaction_count + 1 where id = new.post_id;
    return new;
  elsif (tg_op = 'DELETE') then
    update public.posts set reaction_count = reaction_count - 1 where id = old.post_id;
    return old;
  end if;
  return null;
end;
$$;

create trigger on_post_reaction_change
  after insert or delete on public.post_reactions
  for each row execute function public.update_post_reaction_count();

create or replace function public.update_post_comment_count()
returns trigger
language plpgsql
security definer
as $$
begin
  if (tg_op = 'INSERT') then
    update public.posts set comment_count = comment_count + 1 where id = new.post_id;
    return new;
  elsif (tg_op = 'DELETE') then
    update public.posts set comment_count = comment_count - 1 where id = old.post_id;
    return old;
  end if;
  return null;
end;
$$;

create trigger on_post_comment_change
  after insert or delete on public.post_comments
  for each row execute function public.update_post_comment_count();
```


```sql
create or replace function public.handle_posts_defaults()
returns trigger
language plpgsql
as $$
begin

  if (tg_op = 'INSERT') then
    if new.id is null then
      new.id := gen_random_uuid();
    end if;

    if new.user_id is null then
      new.user_id := auth.uid();
    end if;

    if new.post_at is null then
      new.post_at := now();
    end if;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

create or replace function public.handle_posts_rated_star_update()
returns trigger
language plpgsql
as $$
declare
  v_post_at timestamptz;
  v_old_rated_star double precision;
  v_new_rated_star double precision;
  v_old_rated_star_int integer;
  v_new_rated_star_int integer;
  v_year_month integer;

  v_delta_total integer;
  v_delta_count integer;

  v_place_id uuid;
  v_stars_count_by_value jsonb;
  v_key text;
  v_cnt integer;
begin
  if (old.rated_star is not distinct from new.rated_star) then
    return new;
  end if;

  v_post_at := coalesce(new.post_at, now());
  v_year_month :=
    (extract(year from (v_post_at AT TIME ZONE 'UTC'))::int * 100) +
    extract(month from (v_post_at AT TIME ZONE 'UTC'))::int;

  v_old_rated_star := old.rated_star;
  v_new_rated_star := new.rated_star;

  if v_old_rated_star is not null then
    v_old_rated_star_int := round(v_old_rated_star)::int;
  else
    v_old_rated_star_int := null;
  end if;

  if v_new_rated_star is not null then
    v_new_rated_star_int := round(v_new_rated_star)::int;
  else
    v_new_rated_star_int := null;
  end if;

  v_delta_total :=
    coalesce(v_new_rated_star_int, 0) - coalesce(v_old_rated_star_int, 0);
  v_delta_count :=
    (case when v_new_rated_star_int is not null then 1 else 0 end) -
    (case when v_old_rated_star_int is not null then 1 else 0 end);

  for v_place_id in (
    select pp.place_id
    from public.post_places pp
    where pp.post_id = new.id
  ) loop
    update public.place_monthly_posts pmp
    set
      total_stars = GREATEST(pmp.total_stars + v_delta_total, 0),
      rated_post_count = GREATEST(pmp.rated_post_count + v_delta_count, 0),
      average_stars = case
        when GREATEST(pmp.rated_post_count + v_delta_count, 0) > 0
        then (GREATEST(pmp.total_stars + v_delta_total, 0))::numeric
          / GREATEST(pmp.rated_post_count + v_delta_count, 0)
        else 0
      end,
      updated_at = now()
    where pmp.place_id = v_place_id
      and pmp.year_month = v_year_month;

    select pi.stars_count_by_value
      into v_stars_count_by_value
    from public.place_infos pi
    where pi.place_id = v_place_id;

    if v_stars_count_by_value is null then
      v_stars_count_by_value := '{}'::jsonb;
    end if;

    if v_old_rated_star_int is not null then
      v_key := v_old_rated_star_int::text;
      v_cnt := coalesce((v_stars_count_by_value ->> v_key)::int, 0);
      v_cnt := v_cnt - 1;

      if v_cnt <= 0 then
        v_stars_count_by_value := v_stars_count_by_value - v_key;
      else
        v_stars_count_by_value := jsonb_set(
          v_stars_count_by_value,
          ARRAY[v_key],
          to_jsonb(v_cnt),
          true
        );
      end if;
    end if;

    if v_new_rated_star_int is not null then
      v_key := v_new_rated_star_int::text;
      v_cnt := coalesce((v_stars_count_by_value ->> v_key)::int, 0);
      v_cnt := v_cnt + 1;

      v_stars_count_by_value := jsonb_set(
        v_stars_count_by_value,
        ARRAY[v_key],
        to_jsonb(v_cnt),
        true
      );
    end if;

    update public.place_infos pi
    set
      total_stars = GREATEST(pi.total_stars + v_delta_total, 0),
      rated_post_count = GREATEST(pi.rated_post_count + v_delta_count, 0),
      average_stars = case
        when GREATEST(pi.rated_post_count + v_delta_count, 0) > 0
        then (GREATEST(pi.total_stars + v_delta_total, 0))::numeric
          / GREATEST(pi.rated_post_count + v_delta_count, 0)
        else 0
      end,
      stars_count_by_value = v_stars_count_by_value,
      updated_at = now()
    where pi.place_id = v_place_id;
  end loop;

  return new;
end;
$$;
```

### Draft: `delete_post_with_relations`（適用前・要確認）

`post_images` / `post_places` を先に削除し、投稿者 `p_user_id` が一致する場合のみ `posts` を削除する `SECURITY DEFINER` 関数。**`service_role` のみ EXECUTE**（クライアントからは呼ばない想定）。Storage の実ファイル削除は呼び出し側で `image_paths` を使う。

```sql
create or replace function public.delete_post_with_relations(
  p_post_id uuid,
  p_user_id uuid
)
returns table (
  deleted boolean,
  image_paths text[]
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_image_paths text[];
  v_deleted_count integer;
begin
  select coalesce(array_agg(path), '{}')::text[]
    into v_image_paths
  from public.post_images
  where post_id = p_post_id;

  delete from public.post_images
  where post_id = p_post_id;

  delete from public.post_places
  where post_id = p_post_id;

  delete from public.posts
  where id = p_post_id
    and user_id = p_user_id;

  get diagnostics v_deleted_count = row_count;

  return query
  select (v_deleted_count = 1), v_image_paths;
end;
$$;

revoke all on function public.delete_post_with_relations(uuid, uuid) from public;
revoke execute on function public.delete_post_with_relations(uuid, uuid) from anon, authenticated;
grant execute on function public.delete_post_with_relations(uuid, uuid) to service_role;
```

### Read-only introspection

```sql
select
  t.tgname,
  pg_get_triggerdef(t.oid) as trigger_def
from pg_trigger t
where t.tgrelid = 'public.posts'::regclass
  and not t.tgisinternal
order by t.tgname;

select pg_get_functiondef(p.oid)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('handle_posts_defaults', 'handle_posts_rated_star_update');
```
