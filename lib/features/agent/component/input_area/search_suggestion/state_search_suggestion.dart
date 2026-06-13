import 'package:cluemap/features/agent/component/input_area/search_suggestion/class_suggestion.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/engine_search_suggestion.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/mapbox_search_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 取得した候補を保持し、次のセッションでも再利用するためのキャッシュ。
List<SearchSuggestion> savedSuggestions = [];

/// 入力エリアのテキスト（検索候補用）。文字更新のたびに InputArea が更新する。
final inputTextForSuggestionProvider =
    StateProvider<String>((ref) => '');

final mapboxSearchServiceProvider =
    Provider<MapboxSearchService>((ref) => MapboxSearchService());

/// 検索候補エンジン。候補取得・セッションリセットはここ経由にする。
final engineSearchSuggestionProvider =
    Provider<EngineSearchSuggestion>((ref) =>
        EngineSearchSuggestion(ref.read(mapboxSearchServiceProvider)));

/// 候補を選択したあとに呼ぶ。セッションをリセットし次の検索から新しい Billing になる。
void refreshSearchSession(WidgetRef ref) {
  ref.read(engineSearchSuggestionProvider).refreshSession();
}
