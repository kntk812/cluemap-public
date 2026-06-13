import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:material_symbols_icons/symbols.dart';
import 'package:uuid/uuid.dart';

import 'package:cluemap/features/agent/component/input_area/search_suggestion/class_suggestion.dart';

/// Mapbox Search Box API の suggest を呼び出し、セッション管理（UUID）を行う。
/// 候補を選択したら [refreshSession] を呼び、同一セッションとして請求をまとめる。
class MapboxSearchService {
  MapboxSearchService() : _sessionToken = const Uuid().v4();

  String _sessionToken;

  String get _accessToken => dotenv.env['MAPBOX_PUBLIC_TOKEN'] ?? '';

  /// 候補を選択した後に呼ぶ。次の入力から新しいセッションとして扱う。
  void refreshSession() {
    _sessionToken = const Uuid().v4();
  }

  /// suggest API で検索候補を取得。空クエリの場合は空リスト。
  Future<List<SearchSuggestion>> fetchSuggestions(String query, {double? lat, double? lng}) async {
    final q = query.trim();
    if (q.isEmpty) return [];

    if (_accessToken.isEmpty) {
      throw StateError('MAPBOX_PUBLIC_TOKEN is not set');
    }

    final String proximity = (lat != null && lng != null) ? '&proximity=$lng,$lat' : '';

    final uri = Uri.parse(
      'https://api.mapbox.com/search/searchbox/v1/suggest'
      '?q=${Uri.encodeQueryComponent(q)}'
      '&access_token=$_accessToken'
      '&session_token=$_sessionToken'
      '&language=ja'
      '&limit=5$proximity',
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Mapbox suggest API error: ${response.statusCode}');
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = data['suggestions'] as List<dynamic>? ?? [];
      return list.map(_suggestionFromMap).toList();
    } catch (e) {
      // ここで握りつぶさず、上位 UI がエラー状態として反映できるように再スローする。
      rethrow;
    }
  }

  /// 選択した候補の mapbox_id で retrieve を呼び、座標付きの SearchSuggestion を返す。
  /// suggest と同じ session_token で呼ぶこと（retrieve の前に refreshSession しない）。
  Future<SearchSuggestion?> retrieveFeature(String mapboxId) async {
    if (mapboxId.isEmpty || _accessToken.isEmpty) return null;
    final uri = Uri.parse(
      'https://api.mapbox.com/search/searchbox/v1/retrieve/${Uri.encodeComponent(mapboxId)}'
      '?session_token=$_sessionToken'
      '&access_token=$_accessToken'
      '&language=ja',
    );
    try {
      final response = await http.get(uri);
      if (response.statusCode != 200) {
        return null;
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      final features = data['features'] as List<dynamic>? ?? [];
      if (features.isEmpty) return null;
      return _suggestionFromRetrieveFeature(features.first as Map<String, dynamic>);
    } catch (e) {
      return null;
    }
  }

  /// retrieve レスポンスの feature 1件を SearchSuggestion に変換（座標あり）。
  SearchSuggestion _suggestionFromRetrieveFeature(Map<String, dynamic> feature) {
    final props = feature['properties'] as Map<String, dynamic>? ?? {};
    final geom = feature['geometry'] as Map<String, dynamic>?;
    final coords = geom?['coordinates'] as List<dynamic>?;
    final lng = coords != null && coords.length >= 2 ? (coords[0] as num).toDouble() : 0.0;
    final lat = coords != null && coords.length >= 2 ? (coords[1] as num).toDouble() : 0.0;
    final name = props['name'] as String? ?? '';
    final mapboxId = props['mapbox_id'] as String? ?? '';
    final fullAddress = props['full_address'] as String?;
    final placeFormatted = props['place_formatted'] as String?;
    final subTitle = fullAddress ?? placeFormatted;
    return SearchSuggestion(
      id: mapboxId,
      title: name,
      subTitle: subTitle,
      lat: lat,
      lng: lng,
      source: SuggestionSource.mapbox,
      tags: _tagsFromMap(props),
      icon: Symbols.location_on_rounded,
    );
  }

  /// suggest レスポンスの1件を SearchSuggestion に変換。
  /// suggest では座標が返らないため lat/lng は 0 のまま（選択時に retrieve で取得可能）。
  SearchSuggestion _suggestionFromMap(dynamic map) {
    final m = map as Map<String, dynamic>;
    final name = m['name'] as String? ?? '';
    final mapboxId = m['mapbox_id'] as String? ?? '';
    final fullAddress = m['full_address'] as String?;
    final placeFormatted = m['place_formatted'] as String?;
    final subTitle = fullAddress ?? placeFormatted;

    return SearchSuggestion(
      id: mapboxId,
      title: name,
      subTitle: subTitle,
      lat: 0.0,
      lng: 0.0,
      source: SuggestionSource.mapbox,
      tags: _tagsFromMap(m),
      icon: Symbols.location_on_rounded,
    );
  }

  List<String> _tagsFromMap(Map<String, dynamic> m) {
    final poi = m['poi_category'];
    if (poi is List) {
      return poi.map((e) => e.toString()).toList();
    }
    return const [];
  }
}
