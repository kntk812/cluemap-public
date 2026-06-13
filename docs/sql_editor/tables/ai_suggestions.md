## `public.ai_suggestions` (context snapshot)

AI が地図上で提示する短文キャッシュ。クライアントは **BBox RPC** 経由で読む想定（直接 `select *` も RLS 下で可）。

### DDL

```sql
CREATE TABLE IF NOT EXISTS public.ai_suggestions (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  body text NOT NULL,
  lat double precision NOT NULL,
  lng double precision NOT NULL,
  kind text,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  CONSTRAINT ai_suggestions_pkey PRIMARY KEY (id),
  CONSTRAINT ai_suggestions_lat_range CHECK (lat >= -90::double precision AND lat <= 90::double precision),
  CONSTRAINT ai_suggestions_lng_range CHECK (lng >= -180::double precision AND lng <= 180::double precision)
);

CREATE INDEX IF NOT EXISTS idx_ai_suggestions_lat_lng ON public.ai_suggestions (lat, lng);
CREATE INDEX IF NOT EXISTS idx_ai_suggestions_expires_at ON public.ai_suggestions (expires_at);
```

### RLS / 権限

- `ENABLE ROW LEVEL SECURITY`
- ポリシー `ai_suggestions_select_public`: **anon / authenticated** は `expires_at is null or expires_at > now()` の行のみ `SELECT` 可。
- `GRANT SELECT ON public.ai_suggestions TO anon, authenticated`
- `INSERT` / `UPDATE` / `DELETE` は API ロールに付与していない（バックエンドの `service_role` 等で投入する想定）。

### 地図用 RPC

`SECURITY INVOKER`、`anon` / `authenticated` に `EXECUTE` 付与。

#### `map_posts_in_bbox`

`post_places` → `places` JOIN。BBox 内かつズームに応じて上限件数を抑える。

```sql
CREATE OR REPLACE FUNCTION public.map_posts_in_bbox(
  min_lng double precision,
  min_lat double precision,
  max_lng double precision,
  max_lat double precision,
  zoom double precision DEFAULT NULL,
  row_limit integer DEFAULT 50
)
RETURNS TABLE (
  post_id uuid,
  user_id uuid,
  title text,
  content text,
  post_type text,
  post_at timestamptz,
  reaction_count integer,
  comment_count integer,
  rated_star double precision,
  place_id uuid,
  lat double precision,
  lng double precision
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  WITH bounds AS (
    SELECT
      LEAST(min_lng, max_lng) AS west,
      GREATEST(min_lng, max_lng) AS east,
      LEAST(min_lat, max_lat) AS south,
      GREATEST(min_lat, max_lat) AS north
  ),
  capped AS (
    SELECT
      LEAST(
        GREATEST(COALESCE(row_limit, 50), 1),
        CASE
          WHEN zoom IS NULL OR zoom < 10::double precision THEN 30
          WHEN zoom < 14::double precision THEN 100
          ELSE 500
        END
      )::integer AS lim
  )
  SELECT
    p.id AS post_id,
    p.user_id,
    p.title,
    p.content,
    p.post_type,
    p.post_at,
    p.reaction_count,
    p.comment_count,
    p.rated_star,
    pl.id AS place_id,
    pl.lat,
    pl.lng
  FROM public.post_places pp
  INNER JOIN public.posts p ON p.id = pp.post_id
  INNER JOIN public.places pl ON pl.id = pp.place_id
  CROSS JOIN bounds b
  WHERE pl.lng >= b.west
    AND pl.lng <= b.east
    AND pl.lat >= b.south
    AND pl.lat <= b.north
  ORDER BY p.post_at DESC NULLS LAST
  LIMIT (SELECT lim FROM capped);
$$;
```

#### `map_ai_suggestions_in_bbox`

有効期限内かつ BBox 内の `ai_suggestions`。

```sql
CREATE OR REPLACE FUNCTION public.map_ai_suggestions_in_bbox(
  min_lng double precision,
  min_lat double precision,
  max_lng double precision,
  max_lat double precision,
  zoom double precision DEFAULT NULL,
  row_limit integer DEFAULT 50
)
RETURNS TABLE (
  id uuid,
  body text,
  kind text,
  lat double precision,
  lng double precision,
  created_at timestamptz,
  expires_at timestamptz
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  WITH bounds AS (
    SELECT
      LEAST(min_lng, max_lng) AS west,
      GREATEST(min_lng, max_lng) AS east,
      LEAST(min_lat, max_lat) AS south,
      GREATEST(min_lat, max_lat) AS north
  ),
  capped AS (
    SELECT
      LEAST(
        GREATEST(COALESCE(row_limit, 50), 1),
        CASE
          WHEN zoom IS NULL OR zoom < 10::double precision THEN 30
          WHEN zoom < 14::double precision THEN 100
          ELSE 500
        END
      )::integer AS lim
  )
  SELECT
    s.id,
    s.body,
    s.kind,
    s.lat,
    s.lng,
    s.created_at,
    s.expires_at
  FROM public.ai_suggestions s
  CROSS JOIN bounds b
  WHERE (s.expires_at IS NULL OR s.expires_at > now())
    AND s.lng >= b.west
    AND s.lng <= b.east
    AND s.lat >= b.south
    AND s.lat <= b.north
  ORDER BY s.created_at DESC
  LIMIT (SELECT lim FROM capped);
$$;
```

`REVOKE ALL ... FROM PUBLIC` のうえ `GRANT EXECUTE ... TO anon, authenticated` を両 RPC に付与。

### 適用前の読み取り専用確認（例）

```sql
SELECT EXISTS (
  SELECT 1
  FROM information_schema.tables
  WHERE table_schema = 'public' AND table_name = 'posts'
) AS posts_table_exists;

SELECT EXISTS (
  SELECT 1
  FROM information_schema.tables
  WHERE table_schema = 'public' AND table_name = 'places'
) AS places_table_exists;

SELECT EXISTS (
  SELECT 1
  FROM information_schema.tables
  WHERE table_schema = 'public' AND table_name = 'post_places'
) AS post_places_table_exists;

SELECT EXISTS (
  SELECT 1
  FROM information_schema.tables
  WHERE table_schema = 'public' AND table_name = 'ai_suggestions'
) AS ai_suggestions_table_exists;

SELECT count(*) AS post_places_row_count FROM public.post_places;
SELECT count(*) AS places_row_count FROM public.places;
```
