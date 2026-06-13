import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

// -----------------------------------------------------------------------------
// 地図タップから Place(PoiInfo) を取得 (file_system: operation/map_place_query.dart)
// -----------------------------------------------------------------------------

/// 地図のタップ座標から poi-label をクエリし、[MapPlace] を組み立てる。
/// ヒットしなかった場合は null。
Future<MapPlace?> getPlaceFromTap(
  MapboxMap mapboxMap,
  MapContentGestureContext mapContext,
  BuildContext context,
) async {
  final features = await mapboxMap.queryRenderedFeatures(
    RenderedQueryGeometry.fromScreenCoordinate(mapContext.touchPosition),
    RenderedQueryOptions(layerIds: ['poi-label'], filter: null),
  );

  if (features.isEmpty) return null;

  final feature = features.first;
  final properties =
      feature?.queriedFeature.feature['properties'] as Map<dynamic, dynamic>?;

  if (!context.mounted) return null;

  final l10n = AppLocalizations.of(context)!;
  final String mapboxId =
      feature?.queriedFeature.feature['id']?.toString() ?? '';
  final String name = properties?['name'] ?? l10n.location_unknown;
  final String category =
      properties?['maki'] ?? properties?['category'] ?? l10n.location_category;

  final geometry =
      feature?.queriedFeature.feature['geometry'] as Map<dynamic, dynamic>?;
  Point poiPoint = mapContext.point;
  if (geometry != null && geometry['type'] == 'Point') {
    final coords = geometry['coordinates'] as List<dynamic>;
    poiPoint = Point(
      coordinates: Position(
        (coords[0] as num).toDouble(),
        (coords[1] as num).toDouble(),
      ),
    );
  }

  return MapPlace.fromPoint(
    // Supabase 側の place UUID はまだ無いので空文字。必要になった時点でひも付ける。
    id: '',
    mapboxId: mapboxId,
    point: poiPoint,
    name: name,
    category: category,
    subTitle: '',
  );
}