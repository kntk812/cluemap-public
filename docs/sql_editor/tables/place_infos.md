## `public.place_infos` (context snapshot)

### DDL (from `docs/sql_editor.md`)

```sql
create table public.place_infos (
  place_id uuid not null,
  average_stars numeric not null default 0,
  total_stars integer not null default 0,
  rated_post_count integer not null default 0,
  stars_count_by_value jsonb not null default '{}'::jsonb,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint place_infos_pkey primary key (place_id),
  constraint place_infos_place_id_fkey foreign key (place_id) references public.places(id)
);
```
