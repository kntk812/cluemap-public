## `public.places` (context snapshot)

### DDL (from `docs/sql_editor.md`)

```sql
create table public.places (
  id uuid not null default gen_random_uuid(),
  mapbox_id text,
  lat double precision not null,
  lng double precision not null,
  geom USER-DEFINED default (st_setsrid(st_makepoint(lng, lat), 4326))::geography,
  name text not null default ''::text,
  category text not null default ''::text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint places_pkey primary key (id)
);
```
