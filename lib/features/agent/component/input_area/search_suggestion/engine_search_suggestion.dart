import 'package:cluemap/features/agent/component/input_area/search_suggestion/class_suggestion.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/mapbox_search_service.dart';

/// 検索候補取得の窓口。
/// 現状は Mapbox のみ。将来 Supabase（places）・履歴・お気に入りなどをマージする。
class EngineSearchSuggestion {
  EngineSearchSuggestion(this._mapbox);

  final MapboxSearchService _mapbox;

  /// クエリに応じた候補を返す。空クエリの場合は空リスト。
  Future<List<SearchSuggestion>> fetchSuggestions(String query) {
    return _mapbox.fetchSuggestions(query);
  }

  /// 候補の mapbox_id で retrieve を呼び、座標付きの SearchSuggestion を返す。
  /// refreshSession の前に呼ぶこと（同一 session で retrieve するため）。
  Future<SearchSuggestion?> retrieveFeature(String mapboxId) {
    return _mapbox.retrieveFeature(mapboxId);
  }

  /// 候補選択後に呼ぶ。次の検索から新セッションとして扱う。
  void refreshSession() {
    _mapbox.refreshSession();
  }
}
