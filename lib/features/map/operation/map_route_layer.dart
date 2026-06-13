import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/map/component/route/route_models.dart';

// -----------------------------------------------------------------------------
// 経路プレビュー用 GeoJSON ライン（車・徒歩・自転車・公共交通の徒歩/乗車）
// -----------------------------------------------------------------------------

const String kRoutePreviewSourceId = 'cluemap-route-preview-source';
const String kRoutePreviewLayerId = 'cluemap-route-preview-layer';

/// Mapbox [LineLayer.lineColor] 用 ARGB（0xAARRGGBB）。
int mapboxArgbFromColor(Color color) {
  final a = (color.a * 255.0).round() & 0xff;
  final r = (color.r * 255.0).round() & 0xff;
  final g = (color.g * 255.0).round() & 0xff;
  final b = (color.b * 255.0).round() & 0xff;
  return (a << 24) | (r << 16) | (g << 8) | b;
}

/// Mapbox style [line-color] expression branch value from [mapboxArgbFromColor] output.
///
/// Raw ARGB integers inside a [`match`] are not reliably accepted by the native
/// style engine; use an [`rgba`] array (see mapbox_maps_flutter style tests).
List<Object> rgbaExpressionFromMapboxArgb(int argb) {
  final aByte = (argb >> 24) & 0xff;
  final r = ((argb >> 16) & 0xff).toDouble();
  final g = ((argb >> 8) & 0xff).toDouble();
  final b = (argb & 0xff).toDouble();
  final a = aByte / 255.0;
  return <Object>['rgba', r, g, b, a];
}

/// Data-driven [line-color] for GeoJSON [properties.kind]: `profile` | `walk` | `transit`.
List<Object> routePreviewLineColorMatchExpression({
  required int profileArgb,
  required int walkArgb,
  required int transitArgb,
}) {
  final profile = rgbaExpressionFromMapboxArgb(profileArgb);
  final walk = rgbaExpressionFromMapboxArgb(walkArgb);
  final transit = rgbaExpressionFromMapboxArgb(transitArgb);
  return <Object>[
    'match',
    <Object>['get', 'kind'],
    'profile',
    profile,
    'walk',
    walk,
    'transit',
    transit,
    profile,
  ];
}

/// スタイルにプレビュー用ソース・レイヤが無ければ追加する。
Future<void> ensureRoutePreviewLayer(
  MapboxMap map, {
  required int profileArgb,
  required int walkArgb,
  required int transitArgb,
}) async {
  final style = map.style;
  final exists = await style.styleLayerExists(kRoutePreviewLayerId);
  final expr = routePreviewLineColorMatchExpression(
    profileArgb: profileArgb,
    walkArgb: walkArgb,
    transitArgb: transitArgb,
  );
  if (exists) {
    await style.setStyleLayerProperty(
      kRoutePreviewLayerId,
      'line-color',
      expr,
    );
    return;
  }

  await style.addSource(
    GeoJsonSource(
      id: kRoutePreviewSourceId,
      data: '{"type":"FeatureCollection","features":[]}',
    ),
  );

  await style.addLayer(
    LineLayer(
      id: kRoutePreviewLayerId,
      sourceId: kRoutePreviewSourceId,
      lineCap: LineCap.ROUND,
      lineJoin: LineJoin.ROUND,
      lineWidth: 5.0,
      lineOpacity: 0.92,
      lineColorExpression: expr,
    ),
  );

  try {
    await style.moveStyleLayer(
      kRoutePreviewLayerId,
      LayerPosition(below: 'poi-label'),
    );
  } catch (_) {
    // Style may omit poi-label; default stacking is acceptable.
  }
}

String _routePreviewFeatureCollectionJson(List<RouteMapStroke> strokes) {
  final features = <Map<String, Object?>>[];
  for (var i = 0; i < strokes.length; i++) {
    final s = strokes[i];
    if (s.points.length < 2) continue;
    final coords = s.points
        .map((p) => <num>[p.longitude, p.latitude])
        .toList(growable: false);
    final kindStr = switch (s.kind) {
      RouteMapStrokeKind.profile => 'profile',
      RouteMapStrokeKind.walk => 'walk',
      RouteMapStrokeKind.transit => 'transit',
    };
    features.add(<String, Object?>{
      'type': 'Feature',
      'id': i,
      'properties': <String, Object?>{'kind': kindStr},
      'geometry': <String, Object?>{
        'type': 'LineString',
        'coordinates': coords,
      },
    });
  }

  return jsonEncode(<String, Object?>{
    'type': 'FeatureCollection',
    'features': features,
  });
}

/// [strokes] を GeoJSON としてソースに書き込む（有効な線が無ければ空にする）。
Future<void> setRoutePreviewStrokes(
  MapboxMap map,
  List<RouteMapStroke> strokes,
) async {
  final style = map.style;
  final hasLine = strokes.any((s) => s.points.length >= 2);
  if (!hasLine) {
    await style.setStyleSourceProperty(
      kRoutePreviewSourceId,
      'data',
      '{"type":"FeatureCollection","features":[]}',
    );
    return;
  }

  await style.setStyleSourceProperty(
    kRoutePreviewSourceId,
    'data',
    _routePreviewFeatureCollectionJson(strokes),
  );
}

/// カメラフィット用にストロークを順に連結した座標列（隣接重複を除く）。
List<Position> mergeRouteStrokePositions(List<RouteMapStroke> strokes) {
  final out = <Position>[];
  for (final s in strokes) {
    for (final p in s.points) {
      final pos = Position(p.longitude, p.latitude);
      if (out.isNotEmpty) {
        final last = out.last;
        if (last.lng == pos.lng && last.lat == pos.lat) continue;
      }
      out.add(pos);
    }
  }
  return out;
}

/// プレビュー線を消す（ソースが無い場合は何もしない）。
Future<void> clearRoutePreviewLine(MapboxMap map) async {
  final style = map.style;
  final hasLayer = await style.styleLayerExists(kRoutePreviewLayerId);
  if (!hasLayer) return;
  await style.setStyleSourceProperty(
    kRoutePreviewSourceId,
    'data',
    '{"type":"FeatureCollection","features":[]}',
  );
}
