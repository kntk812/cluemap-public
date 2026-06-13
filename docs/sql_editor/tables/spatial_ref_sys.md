## `public.spatial_ref_sys` (context snapshot)

### DDL (from `docs/sql_editor.md`)

```sql
create table public.spatial_ref_sys (
  srid integer not null check (srid > 0 and srid <= 998999),
  auth_name character varying,
  auth_srid integer,
  srtext character varying,
  proj4text character varying,
  constraint spatial_ref_sys_pkey primary key (srid)
);
```

