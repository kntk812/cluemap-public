import 'dart:async';
import 'dart:convert';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

// -----------------------------------------------------------------------------
// ピンまわりのアニメーション (file_system: operation/map_pin_animation.dart)
// ドロップ・リップル。リップル用レイヤーIDは deleteAllPins で参照するため export する。
// -----------------------------------------------------------------------------

const String rippleLayerId = 'ripple-layer';
const String rippleSourceId = 'ripple-source';

/// ピンを上から降らせるアニメーション
void animatePinDrop(
  PointAnnotationManager manager,
  PointAnnotation annotation,
) {
  const int steps = 15;
  const double startOffset = -40.0;
  int currentStep = 0;

  Timer.periodic(const Duration(milliseconds: 16), (timer) {
    currentStep++;
    double progress = currentStep / steps;
    double currentOffset = startOffset * (1.0 - progress * progress);

    if (currentStep >= steps) {
      currentOffset = 0.0;
      timer.cancel();
    }

    annotation.iconOffset = [0.0, currentOffset];
    manager.update(annotation);
  });
}

/// リップル（波紋）アニメーションを実行する
Future<void> startRippleAnimation(MapboxMap mapboxMap, Point point) async {
  final style = mapboxMap.style;

  final source = GeoJsonSource(id: rippleSourceId, data: jsonEncode({
    "type": "Feature",
    "geometry": {
      "type": "Point",
      "coordinates": [point.coordinates.lng, point.coordinates.lat],
    },
  }));

  await style.addSource(source);

  final layer = CircleLayer(
    id: rippleLayerId,
    sourceId: rippleSourceId,
    circleRadius: 0.0,
    circleColor: 0xFFFF6B6B,
    circleOpacity: 0.6,
    circleStrokeWidth: 2.0,
    circleStrokeColor: 0xFFFF6B6B,
  );

  await style.addLayer(layer);
  await style.moveStyleLayer(rippleLayerId, LayerPosition(below: 'poi-label'));

  double radius = 0.0;
  double opacity = 0.6;
  const int steps = 20;
  const int durationMs = 600;

  Timer.periodic(Duration(milliseconds: durationMs ~/ steps), (timer) {
    radius += 40.0 / steps;
    opacity -= 0.6 / steps;

    if (timer.tick >= steps) {
      timer.cancel();
      style.removeStyleLayer(rippleLayerId);
      style.removeStyleSource(rippleSourceId);
      return;
    }

    style.setStyleLayerProperty(rippleLayerId, 'circle-radius', radius);
    style.setStyleLayerProperty(rippleLayerId, 'circle-opacity', opacity);
    style.setStyleLayerProperty(rippleLayerId, 'circle-stroke-opacity', opacity);
  });
}