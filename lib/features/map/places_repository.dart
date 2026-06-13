import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase `places` テーブルへのアクセスを集約する。
class PlacesRepository {
  PlacesRepository(this._client);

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
    if (mapboxId.isEmpty) {
      debugPrint('PlacesRepository.ensurePlaceFromMapbox: empty mapboxId, skip');
      return null;
    }

    try {
      // 1. 既存レコードを mapbox_id で検索
      final existing = await _client
          .from('places')
          .select('id')
          .eq('mapbox_id', mapboxId)
          .limit(1)
          .maybeSingle();

      final existingId = existing != null ? existing['id'] as String? : null;
      if (existingId != null) {
        debugPrint(
          'PlacesRepository.ensurePlaceFromMapbox: hit existing place id=$existingId for mapbox_id=$mapboxId',
        );
        return existingId;
      }

      // 2. なければ INSERT（name / category は空文字で保存）
      final inserted = await _client
          .from('places')
          .insert({
            'mapbox_id': mapboxId,
            'lat': lat,
            'lng': lng,
            'name': '',
            'category': '',
          })
          .select('id')
          .single();

      final newId = inserted['id'] as String?;
      debugPrint(
        'PlacesRepository.ensurePlaceFromMapbox: inserted new place id=$newId for mapbox_id=$mapboxId',
      );
      return newId;
    } on PostgrestException catch (e) {
      debugPrint('PlacesRepository.ensurePlaceFromMapbox: PostgrestException $e');
      return null;
    } catch (e) {
      debugPrint('PlacesRepository.ensurePlaceFromMapbox: unexpected error $e');
      return null;
    }
  }
}

final placesRepository = PlacesRepository(Supabase.instance.client);

