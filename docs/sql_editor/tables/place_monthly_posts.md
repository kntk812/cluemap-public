## `public.place_monthly_posts` (context snapshot)

### DDL (from `docs/sql_editor.md`)

```sql
create table public.place_monthly_posts (
  place_id uuid not null,
  year_month integer not null,
  average_stars numeric not null default 0,
  total_stars integer not null default 0,
  rated_post_count integer not null default 0,
  post_ids array not null default '{}'::uuid[],
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint place_monthly_posts_pkey primary key (place_id, year_month),
  constraint place_monthly_posts_place_id_fkey foreign key (place_id) references public.places(id)
);
```
