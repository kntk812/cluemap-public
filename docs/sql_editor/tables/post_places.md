## `public.post_places` (context snapshot)

### DDL (from `docs/sql_editor.md`)

```sql
create table public.post_places (
  post_id uuid not null,
  place_id uuid not null,
  constraint post_places_pkey primary key (post_id, place_id),
  constraint post_places_post_id_fkey foreign key (post_id) references public.posts(id),
  constraint post_places_place_id_fkey foreign key (place_id) references public.places(id)
);
```

### Triggers / Functions (from `docs/sql_editor.md`)

- `trg_handle_post_places_monthly_upsert` → `public.handle_post_places_monthly_upsert()` (AFTER INSERT)\n  - upserts into `place_monthly_posts` and `place_infos`

### Function definition (current snapshot)

```sql
create or replace function public.handle_post_places_monthly_upsert()
returns trigger
language plpgsql
as $$
declare
  v_post_at timestamptz;
  v_rated_star double precision;
  v_rated_star_int integer;
  v_year_month integer;
begin
  select p.post_at, p.rated_star
    into v_post_at, v_rated_star
  from public.posts p
  where p.id = new.post_id;

  v_post_at := coalesce(v_post_at, now());

  v_year_month :=
    (extract(year from (v_post_at AT TIME ZONE 'UTC'))::int * 100) +
    extract(month from (v_post_at AT TIME ZONE 'UTC'))::int;

  if v_rated_star is not null then
    v_rated_star_int := round(v_rated_star)::int;
  else
    v_rated_star_int := null;
  end if;

  insert into public.place_monthly_posts as pmp (
    place_id,
    year_month,
    post_ids,
    average_stars,
    total_stars,
    rated_post_count,
    created_at,
    updated_at
  )
  values (
    new.place_id,
    v_year_month,
    array[new.post_id]::uuid[],
    case when v_rated_star_int is not null then v_rated_star_int::numeric else 0 end,
    case when v_rated_star_int is not null then v_rated_star_int else 0 end,
    case when v_rated_star_int is not null then 1 else 0 end,
    now(),
    now()
  )
  on conflict (place_id, year_month) do update
  set
    post_ids = array_append(pmp.post_ids, new.post_id),
    average_stars = case
      when v_rated_star_int is not null and (pmp.rated_post_count + 1) > 0
      then ((pmp.total_stars + v_rated_star_int)::numeric / (pmp.rated_post_count + 1))
      else pmp.average_stars
    end,
    total_stars = case
      when v_rated_star_int is not null
      then (pmp.total_stars + v_rated_star_int)
      else pmp.total_stars
    end,
    rated_post_count = case
      when v_rated_star_int is not null
      then (pmp.rated_post_count + 1)
      else pmp.rated_post_count
    end,
    updated_at = now();

  insert into public.place_infos as pi (
    place_id,
    average_stars,
    total_stars,
    rated_post_count,
    stars_count_by_value,
    metadata,
    created_at,
    updated_at
  )
  values (
    new.place_id,
    case when v_rated_star_int is not null then v_rated_star_int::numeric else 0 end,
    case when v_rated_star_int is not null then v_rated_star_int else 0 end,
    case when v_rated_star_int is not null then 1 else 0 end,
    case
      when v_rated_star_int is not null
      then jsonb_build_object(v_rated_star_int::text, 1)
      else '{}'::jsonb
    end,
    '{}'::jsonb,
    now(),
    now()
  )
  on conflict (place_id) do update
  set
    average_stars = case
      when v_rated_star_int is not null and (pi.rated_post_count + 1) > 0
      then ((pi.total_stars + v_rated_star_int)::numeric / (pi.rated_post_count + 1))
      else pi.average_stars
    end,
    total_stars = case
      when v_rated_star_int is not null
      then (pi.total_stars + v_rated_star_int)
      else pi.total_stars
    end,
    rated_post_count = case
      when v_rated_star_int is not null
      then (pi.rated_post_count + 1)
      else pi.rated_post_count
    end,
    stars_count_by_value = case
      when v_rated_star_int is not null
      then jsonb_set(
        pi.stars_count_by_value,
        ARRAY[v_rated_star_int::text],
        to_jsonb(COALESCE((pi.stars_count_by_value ->> v_rated_star_int::text), '0')::int + 1),
        true
      )
      else pi.stars_count_by_value
    end,
    updated_at = now();

  return new;
end;
$$;
```

### Read-only introspection

```sql
select
  t.tgname,
  pg_get_triggerdef(t.oid) as trigger_def
from pg_trigger t
where t.tgrelid = 'public.post_places'::regclass
  and not t.tgisinternal
order by t.tgname;

select pg_get_functiondef(p.oid)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('handle_post_places_monthly_upsert');
```
