import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/map/places_repository.dart';

/// `places` テーブル用のヘルパー。
/// - Mapbox から取得したスポットを、必要に応じて `places` に INSERT する
/// - すでに存在する場合は既存レコードの `id` を返す
///
/// スキーマ（docs/sql_editor.md より）:
/// ```sql
/// create table public.places (
///   id uuid primary key default gen_random_uuid(),
///   mapbox_id text,
///   lat double precision not null,
///   lng double precision not null,
///   geom geography(POINT, 4326) generated always as (
///     st_setsrid(st_makepoint(lng, lat), 4326)::geography
///   ) stored,
///   name text not null default '',
///   category text not null default '',
///   created_at timestamptz default now(),
///   updated_at timestamptz default now()
/// );
/// ```
class PlacesTable {
  PlacesTable(this._client);

  final SupabaseClient _client;

  /// Mapbox 由来のスポットを `places` にひも付ける。
  ///
  /// 1. `mapbox_id` が一致する行を検索し、あればその `id` を返す
  /// 2. なければ新規 INSERT（`name` / `category` は規約的に空文字で保存）し、生成された `id` を返す
  Future<String?> ensurePlaceFromMapbox({
    required String mapboxId,
    required double lat,
    required double lng,
  }) async {
    return PlacesRepository(_client).ensurePlaceFromMapbox(
      mapboxId: mapboxId,
      lat: lat,
      lng: lng,
    );
  }
}

/// グローバルに使える `PlacesTable` インスタンス。
final placesTable = PlacesTable(Supabase.instance.client);
