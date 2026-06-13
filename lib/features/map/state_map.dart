import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/map/component/route/route_models.dart';

/// ベースマップに重ねるルートのプレビュー折れ線（Mapbox 単一路線または公共交通の徒歩/乗車別）。
class MapRoutePreviewState {
  const MapRoutePreviewState({
    required this.strokes,
    this.fitCamera = true,
  });

  final List<RouteMapStroke> strokes;
  final bool fitCamera;
}

/// ルートシートと [MapSection] の間でプレビュー線を共有する。
final mapRoutePreviewProvider =
    StateProvider<MapRoutePreviewState?>((ref) => null);

// ------------------------------ Provider ------------------------------
/// Mapbox のインスタンスを保持するプロバイダー
final mapboxMapProvider = StateProvider<MapboxMap?>((ref) => null);

/// ピン（アノテーション）管理マネージャーのプロバイダー
final pointAnnotationManagerProvider =
    StateProvider<PointAnnotationManager?>((ref) => null);

/// 地図の初期読み込み状態。
/// 地球儀が表示されるのを防ぐため、初期位置が設定されるまでは true。
final isMapLoadingProvider = StateProvider<bool>((ref) => true);

// ------------------------------ Constant ------------------------------
/// 地図 UI の余白・マージン用の基準値
const double kBaseMargin = 8.0;
