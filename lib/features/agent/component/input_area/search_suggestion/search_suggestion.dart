import 'dart:async';

import 'package:cluemap/features/agent/component/input_area/search_suggestion/class_suggestion.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/state_search_suggestion.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/widget_search_suggestion_item.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/features/map/operation/map_camera.dart';
import 'package:cluemap/features/map/operation/map_pin.dart';
import 'package:cluemap/features/map/state_map.dart';
import 'package:cluemap/features/map/places_repository.dart';
import 'package:cluemap/features/home/modal/home_sheet_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:material_symbols_icons/symbols.dart';

class SearchSuggestionView extends ConsumerStatefulWidget {
  const SearchSuggestionView({
    super.key,
    this.dragController,
    this.scrollController,
    this.onTapSuggestionItem,
  });

  final DraggableScrollableController? dragController;
  final ScrollController? scrollController;
  final VoidCallback? onTapSuggestionItem;

  @override
  ConsumerState<SearchSuggestionView> createState() =>
      _SearchSuggestionViewState();
}

class _SearchSuggestionViewState extends ConsumerState<SearchSuggestionView> {
  Position? _currentPosition;

  // requestId により、直近以外のレスポンスを UI に反映しない。
  int _activeRequestId = 0;
  Timer? _debounceTimer;

  List<SearchSuggestion> _suggestions = [];
  String? _errorMessage;
  bool _didScheduleInitialFetch = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentPosition();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onInputTextChanged(String input) {
    if (!mounted) return;

    final query = input.trim();
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _errorMessage = null;
      });
      return;
    }

    // debounce 後にのみ検索を実行する。
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _fetchSuggestions(query);
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    final requestId = ++_activeRequestId;

    setState(() {
      _errorMessage = null;
    });

    try {
      final list = await ref
          .read(engineSearchSuggestionProvider)
          .fetchSuggestions(query);
      if (!mounted) return;
      if (requestId != _activeRequestId) return;

      setState(() {
        _suggestions = list;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (requestId != _activeRequestId) return;

      final l10n = AppLocalizations.of(context);

      // ネットワーク/設定エラー等を握りつぶさず UI 状態に反映する。
      setState(() {
        _suggestions = [];
        _errorMessage = l10n?.agent_error_general ?? 'An error occurred';
      });
    }
  }

  Future<void> _loadCurrentPosition() async {
    try {
      final pos = await Geolocator.getLastKnownPosition();
      if (mounted) {
        setState(() {
          _currentPosition = pos;
        });
      }
      // バックグラウンドで最新を取得しておく
      final latestPos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _currentPosition = latestPos;
        });
      }
    } catch (_) {
      // 権限がない場合など
    }
  }

  @override
  Widget build(BuildContext context) {
    // Riverpod の制約により、ref.listen は build 内でのみ呼ぶ。
    // また、条件付きで呼ぶと購読が外れる可能性があるため無条件に登録する。
    ref.listen<String>(inputTextForSuggestionProvider, (_, next) {
      _onInputTextChanged(next);
    });

    if (!_didScheduleInitialFetch) {
      _didScheduleInitialFetch = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final initial = ref.read(inputTextForSuggestionProvider);
        _onInputTextChanged(initial);
      });
    }

    final itemCount = _errorMessage != null ? 1 : _suggestions.length;

    return Container(
      padding: const EdgeInsets.only(top: 64),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Stack(
        children: [
          ListView.separated(
            controller: widget.scrollController,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: itemCount,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              indent: 70,
              color: Color(0xFFEEEEEE),
            ),
            itemBuilder: (context, index) {
              if (_errorMessage != null) {
                final errorColor = Theme.of(context).colorScheme.error;
                return SizedBox(
                  height: 64,
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Symbols.error_outline,
                          color: errorColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _errorMessage!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: errorColor,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final suggestion = _suggestions[index];
              return WidgetSearchSuggestionItem(
                suggestion: suggestion,
                currentPosition: _currentPosition,
                onTap: () => _handleSuggestionTap(suggestion),
              );
            },
          ),
          // 上部のフェード：ShaderMaskは重いため、単純なグラデーションで代替
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 30,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Colors.white.op00,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // 下部のフェード
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 30,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.white,
                      Colors.white.op00,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 候補タップ時: 座標がなければ retrieve で取得 → セッション更新・シート最大化・Place シート・ピン・カメラ
  Future<void> _handleSuggestionTap(SearchSuggestion suggestion) async {
    widget.onTapSuggestionItem?.call();

    // suggest は座標を返さないため、座標が無ければ retrieve で取得（retrieve は refreshSession の前に呼ぶ）
    var resolved = suggestion;
    final hasCoords = suggestion.lat != null &&
        suggestion.lng != null &&
        (suggestion.lat != 0.0 || suggestion.lng != 0.0);
    if (!hasCoords && suggestion.id.isNotEmpty) {
      final retrieved = await ref
          .read(engineSearchSuggestionProvider)
          .retrieveFeature(suggestion.id);
      if (retrieved != null) resolved = retrieved;
    }
    refreshSearchSession(ref);

    final hasResolvedCoords = resolved.lat != null &&
        resolved.lng != null &&
        (resolved.lat != 0.0 || resolved.lng != 0.0);
    if (!hasResolvedCoords) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(l10n.map_placeResolveFailed)),
      );
      return;
    }

    // Supabase places に保存（なければ INSERT）して UUID を取得
    final placeId = await placesRepository.ensurePlaceFromMapbox(
      mapboxId: resolved.id,
      lat: resolved.lat!,
      lng: resolved.lng!,
    );

    final point = mapbox.Point(
      coordinates: mapbox.Position(resolved.lng!, resolved.lat!),
    );
    final place = MapPlace.fromPoint(
      // Supabase place UUID（null の場合は空文字にフォールバック）
      id: placeId ?? '',
      mapboxId: resolved.id,
      point: point,
      name: resolved.title,
      category: resolved.subTitle ?? '',
      subTitle: resolved.subTitle ?? '',
    );

    ref.read(homeSheetCoordinatorProvider).openPlace(
          place,
          currentTopExtent: null,
        );

    final mapboxMap = ref.read(mapboxMapProvider);
    final manager = ref.read(pointAnnotationManagerProvider);
    if (mapboxMap == null || manager == null) return;
    if (!mounted) return;
    await showPinAt(manager, mapboxMap, place);
    if (!mounted) return;
    await moveCameraToPoint(context, mapboxMap, point);
  }
}
