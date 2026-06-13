import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

/// 緯度・経度を保持するクラス。
/// Mapbox 用に [lng, lat] リストが必要な場合は [toMapboxList] を使用する。
class LatLng {
  final double latitude;
  final double longitude;

  const LatLng({
    required this.latitude,
    required this.longitude,
  });

  /// Mapbox 用 [lng, lat] リストを返す
  List<double> toMapboxList() => [longitude, latitude];

  /// Mapbox の Point から LatLng を生成
  factory LatLng.fromPoint(Point point) {
    final pos = point.coordinates;
    return LatLng(
      latitude: pos.lat.toDouble(),
      longitude: pos.lng.toDouble(),
    );
  }
}
