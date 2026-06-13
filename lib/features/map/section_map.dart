import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/features/map/component/map_loading.dart';
import 'package:cluemap/features/map/operation/map_camera.dart';
import 'package:cluemap/features/map/operation/map_route_layer.dart';
import 'package:cluemap/features/map/operation/map_initializer.dart';
import 'package:cluemap/features/map/operation/map_pin.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/features/map/state_map.dart';
import 'package:cluemap/features/home/modal/home_sheet_coordinator.dart';
import 'package:cluemap/features/map/operation/map_place_query.dart';
import 'package:cluemap/features/bottom_nav_bar_height.dart';
import 'package:cluemap/features/map/places_repository.dart';
import 'package:cluemap/features/post/place_posts_provider.dart';

// -----------------------------------------------------------------------------
// Map のメイン (file_system: section_map.dart)
// home_page の一部として地図を表示するセクション。
// 初期化・カメラ・ピンは operation/、ローディング UI は component/ に委譲する。
// -----------------------------------------------------------------------------

/// 地図メインのセクションウィジェット。
/// [MapWidget] とローディングオーバーレイを重ね、作成時は [initializeMap]、タップ時は POI 取得・ピン表示・シート表示・カメラ調整を行う。
class MapSection extends ConsumerWidget {
  const MapSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double topSafeArea = MediaQuery.of(context).padding.top;
    final double bottomSafeInset = MediaQuery.of(context).viewPadding.bottom;
    final double bottomPadding = bottomNavBarTotalHeight(context);
    final isMapLoading = ref.watch(isMapLoadingProvider);
    final bool isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    // Agent の search_place 結果があれば複数件ピン表示
    ref.listen(agentPlacesToShowProvider, (prev, next) {
      if (next.isEmpty) return;
      final manager = ref.read(pointAnnotationManagerProvider);
      final mapboxMap = ref.read(mapboxMapProvider);
      if (manager != null && mapboxMap != null) {
        showMultiplePins(manager, mapboxMap, next);
        if (context.mounted) {
          moveCameraToPlaces(context, mapboxMap, next);
        }
      }
    });

    ref.listen<MapRoutePreviewState?>(mapRoutePreviewProvider,
        (previous, next) {
      unawaited(_syncMapRoutePreviewOverlay(context, ref, next));
    });

    return Stack(
      children: [
        MapWidget(
          styleUri: "mapbox://styles/supertakuto/cmkqby3ak004d01r8abwhfnx2",
          onMapCreated: (mapboxMap) async {
            final container = ProviderScope.containerOf(context);
            await initializeMap(
              container,
              context,
              mapboxMap,
              topSafeArea: topSafeArea,
              bottomPadding: bottomPadding,
              bottomSafeInset: bottomSafeInset,
              isIOS: isIOS,
            );
          },
          onCameraChangeListener: (_) {
            final mapboxMap = ref.read(mapboxMapProvider);
            if (mapboxMap != null) {
              unawaited(setScaleBarVisibility(mapboxMap, visible: true));
            }
          },
          onMapIdleListener: (_) {
            final mapboxMap = ref.read(mapboxMapProvider);
            if (mapboxMap != null) {
              unawaited(setScaleBarVisibility(mapboxMap, visible: false));
            }
          },
          onTapListener: (mapContext) async {
            await _onMapTap(context, ref, mapContext);
          },
        ),
        if (isMapLoading) const MapLoadingOverlay(),
      ],
    );
  }

  /// 地図タップ時: Place 取得 → ピン表示 → シート表示 → カメラ調整
  Future<void> _onMapTap(
    BuildContext context,
    WidgetRef ref,
    MapContentGestureContext mapContext,
  ) async {
    final mapboxMap = ref.read(mapboxMapProvider);
    if (mapboxMap == null) return;

    final basePlace = await getPlaceFromTap(mapboxMap, mapContext, context);
    if (basePlace == null || !context.mounted) return;

    // Supabase places に保存（なければ INSERT）して UUID を取得
    final placeId = await placesRepository.ensurePlaceFromMapbox(
      mapboxId: basePlace.mapboxId,
      lat: basePlace.latLng.latitude,
      lng: basePlace.latLng.longitude,
    );

    final mapPlace = MapPlace.fromPoint(
      id: placeId ?? '',
      mapboxId: basePlace.mapboxId,
      point: basePlace.point,
      name: basePlace.name,
      category: basePlace.category,
      subTitle: basePlace.subTitle,
    );

    await showPinAt(
      ref.read(pointAnnotationManagerProvider),
      ref.read(mapboxMapProvider),
      mapPlace,
    );

    // シート表示前に投稿データのプリフェッチを開始
    if (placeId != null && placeId.isNotEmpty) {
      ref.read(placePostsProvider(placeId).future);
    }

    if (!context.mounted) return;
    ref.read(homeSheetCoordinatorProvider).openPlace(
          mapPlace,
          currentTopExtent: null,
        );

    await moveCameraToPoint(context, mapboxMap, mapPlace.point);
  }
}

Future<void> _syncMapRoutePreviewOverlay(
  BuildContext context,
  WidgetRef ref,
  MapRoutePreviewState? state,
) async {
  final mapboxMap = ref.read(mapboxMapProvider);
  if (mapboxMap == null) return;

  if (state == null || state.strokes.isEmpty) {
    await clearRoutePreviewLine(mapboxMap);
    return;
  }

  final colorScheme = Theme.of(context).colorScheme;
  await ensureRoutePreviewLayer(
    mapboxMap,
    profileArgb: mapboxArgbFromColor(colorScheme.primary),
    walkArgb: mapboxArgbFromColor(colorScheme.secondary),
    transitArgb: mapboxArgbFromColor(colorScheme.tertiary),
  );
  await setRoutePreviewStrokes(mapboxMap, state.strokes);

  if (!context.mounted) return;
  if (state.fitCamera) {
    final path = mergeRouteStrokePositions(state.strokes);
    if (path.length >= 2) {
      await moveCameraToRoutePreview(context, mapboxMap, path);
    }
  }
}
