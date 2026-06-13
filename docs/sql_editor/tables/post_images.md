## `public.post_images` (context snapshot)

### DDL (from `docs/sql_editor.md`)

```sql
create table public.post_images (
  id uuid not null default gen_random_uuid(),
  post_id uuid not null,
  path text not null,
  description text,
  location USER-DEFINED,
  taken_at timestamp with time zone,
  display_order integer default 0,
  constraint post_images_pkey primary key (id),
  constraint post_images_post_id_fkey foreign key (post_id) references public.posts(id)
);
```

### Triggers / Functions (from `docs/sql_editor.md`)

- `trg_handle_post_images_defaults` → `public.handle_post_images_defaults()` (BEFORE INSERT)\n  - sets id/taken_at defaults

### Function definition (current snapshot)

```sql
create or replace function public.handle_post_images_defaults()
returns trigger
language plpgsql
as $$
begin
  if new.id is null then
    new.id := gen_random_uuid();
  end if;

  if new.taken_at is null then
    new.taken_at := now();
  end if;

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
where t.tgrelid = 'public.post_images'::regclass
  and not t.tgisinternal
order by t.tgname;

select pg_get_functiondef(p.oid)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('handle_post_images_defaults');
```
