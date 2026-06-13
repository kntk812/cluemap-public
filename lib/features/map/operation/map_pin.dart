import 'dart:async';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:flutter/services.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/map/operation/map_pin_animation.dart';

// -----------------------------------------------------------------------------
// ピンの追加・削除・選択 (file_system: operation/map_pin.dart)
// -----------------------------------------------------------------------------

/// 既存のピンをすべて削除し、poi-label の設定をリセットする。
Future<void> deleteAllPins(
  PointAnnotationManager? manager,
  MapboxMap? mapboxMap,
) async {
  await manager?.deleteAll();

  if (mapboxMap != null) {
    final style = mapboxMap.style;

    // poi-labelを元に戻す
    await style.setStyleLayerProperty('poi-label', 'text-opacity', 1.0);
    await style.setStyleLayerProperty('poi-label', 'icon-opacity', 1.0);

    // リップルレイヤーがあれば削除
    if (await style.styleLayerExists(rippleLayerId)) {
      await style.removeStyleLayer(rippleLayerId);
    }
    if (await style.styleSourceExists(rippleSourceId)) {
      await style.removeStyleSource(rippleSourceId);
    }
  }
}

/// 選択ピン画像のキャッシュ
Uint8List? _selectedPinImageCache;

/// 指定した座標に複数のピンを表示する。
Future<void> showMultiplePins(
  PointAnnotationManager? manager,
  MapboxMap? mapboxMap,
  List<MapPlace> places,
) async {
  _selectedPinImageCache ??=
      (await rootBundle.load('assets/images/selected_pin.png'))
          .buffer
          .asUint8List();

  if (manager == null) return;

  await deleteAllPins(manager, mapboxMap);

  if (places.isEmpty) return;

  if (mapboxMap != null) {
    final style = mapboxMap.style;
    // 全てのPOIラベルを非表示にする
    final filterIds = places.map((p) => int.tryParse(p.mapboxId) ?? p.mapboxId).toList();
    final opacityExpr = [
      'case',
      ['in', ['id'], ['literal', filterIds]],
      0.0,
      1.0
    ];
    await style.setStyleLayerProperty('poi-label', 'text-opacity', opacityExpr);
    await style.setStyleLayerProperty('poi-label', 'icon-opacity', opacityExpr);
  }

  final optionsList = places.map((place) {
    return PointAnnotationOptions(
      geometry: place.point,
      image: _selectedPinImageCache!,
      iconSize: 1.0,
      iconAnchor: IconAnchor.BOTTOM,
      iconOffset: [0.0, 0.0],
      textField: place.name,
      textAnchor: TextAnchor.TOP,
      textOffset: [0.0, 0.25],
      textColor: 0xFFE60012,
      textSize: 14.0,
      textHaloColor: 0xFFFFFFFF,
      textHaloWidth: 2.0,
      textHaloBlur: 1.0,
    );
  }).toList();

  await manager.createMulti(optionsList);
}

/// 指定した座標に選択ピンを 1 本だけ表示する。
/// 同時に、リップルアニメーションを行う。
Future<void> showPinAt(
  PointAnnotationManager? manager,
  MapboxMap? mapboxMap,
  MapPlace place,
) async {
  _selectedPinImageCache ??=
      (await rootBundle.load('assets/images/selected_pin.png'))
          .buffer
          .asUint8List();

  if (manager == null) return;

  // 以前のピンと設定をリセット
  await deleteAllPins(manager, mapboxMap);

  if (mapboxMap != null) {
    final style = mapboxMap.style;

    // 指定した POI のラベルを非表示にする
    final filterId = int.tryParse(place.mapboxId) ?? place.mapboxId;
    final opacityExpr = [
      'case',
      ['==', ['id'], filterId],
      0.0,
      1.0
    ];
    await style.setStyleLayerProperty('poi-label', 'text-opacity', opacityExpr);
    await style.setStyleLayerProperty('poi-label', 'icon-opacity', opacityExpr);

    startRippleAnimation(mapboxMap, place.point);
  }

  // ピンを表示
  final annotation = await manager.create(
    PointAnnotationOptions(
      geometry: place.point,
      image: _selectedPinImageCache!,
      iconSize: 1.0,
      iconAnchor: IconAnchor.BOTTOM,
      iconOffset: [0.0, -40.0], // 最初は40px上に配置
      textField: place.name,
      textAnchor: TextAnchor.TOP,
      textOffset: [0.0, 0.25],
      textColor: 0xFFE60012,
      textSize: 16.5,
      textHaloColor: 0xFFFFFFFF,
      textHaloWidth: 2.0,
      textHaloBlur: 1.0,
    ),
  );

  animatePinDrop(manager, annotation);
}