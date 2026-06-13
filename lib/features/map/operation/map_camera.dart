import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/bottom_nav_bar_height.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/features/map/state_map.dart';

/// ピンが見やすい位置に来るようにカメラを移動する。
/// 画面下部（BottomNavigationBar 等）の重なりを避けるパディングを適用する。
Future<void> moveCameraToPoint(
  BuildContext context,
  MapboxMap mapboxMap,
  Point point,
) async {
  final cameraState = await mapboxMap.getCameraState();
  if (!context.mounted) return;

  final bottomPadding = bottomNavBarTotalHeight(context);

  await mapboxMap.easeTo(
    CameraOptions(
      center: point,
      padding: MbxEdgeInsets(
        top: 0,
        left: 0,
        right: 0,
        bottom: bottomPadding,
      ),
      zoom: cameraState.zoom,
      bearing: cameraState.bearing,
      pitch: cameraState.pitch,
    ),
    MapAnimationOptions(duration: 600),
  );
}

/// 複数の場所（ピン）が収まるようにカメラを調整する。
Future<void> moveCameraToPlaces(
  BuildContext context,
  MapboxMap mapboxMap,
  List<MapPlace> places,
) async {
  if (places.isEmpty) return;
  if (places.length == 1) {
    await moveCameraToPoint(context, mapboxMap, places.first.point);
    return;
  }

  final media = MediaQuery.of(context);
  final top = media.padding.top + kBaseMargin + 32;
  final bottom = bottomNavBarTotalHeight(context) + 200;
  final horizontal = kBaseMargin + 12;

  final points = places.map((p) => p.point).toList();
  final padding = MbxEdgeInsets(
    top: top,
    left: horizontal,
    right: horizontal,
    bottom: bottom,
  );

  final cameraState = await mapboxMap.getCameraState();
  if (!context.mounted) return;

  final camera = await mapboxMap.cameraForCoordinatesPadding(
    points,
    CameraOptions(
      center: cameraState.center,
      zoom: cameraState.zoom,
      bearing: cameraState.bearing,
      pitch: cameraState.pitch,
    ),
    padding,
    null,
    null,
  );

  await mapboxMap.easeTo(
    camera,
    MapAnimationOptions(duration: 600),
  );
}

/// 経路プレビューが収まるようにカメラを調整する（下部ナビ・ルートシート相当の余白を確保）。
Future<void> moveCameraToRoutePreview(
  BuildContext context,
  MapboxMap mapboxMap,
  List<Position> path,
) async {
  if (path.isEmpty) return;
  if (path.length == 1) {
    await moveCameraToPoint(
      context,
      mapboxMap,
      Point(coordinates: path.first),
    );
    return;
  }

  final media = MediaQuery.of(context);
  final top = media.padding.top + kBaseMargin + 32;
  final bottom = bottomNavBarTotalHeight(context) + 200;
  final horizontal = kBaseMargin + 12;

  final points = path.map((p) => Point(coordinates: p)).toList();
  final padding = MbxEdgeInsets(
    top: top,
    left: horizontal,
    right: horizontal,
    bottom: bottom,
  );

  final cameraState = await mapboxMap.getCameraState();
  if (!context.mounted) return;

  final camera = await mapboxMap.cameraForCoordinatesPadding(
    points,
    CameraOptions(
      center: cameraState.center,
      zoom: cameraState.zoom,
      bearing: cameraState.bearing,
      pitch: cameraState.pitch,
    ),
    padding,
    null,
    null,
  );
  if (!context.mounted) return;

  await mapboxMap.easeTo(
    camera,
    MapAnimationOptions(duration: 650),
  );
}
