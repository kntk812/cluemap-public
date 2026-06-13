import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/map/class/class_latlang.dart';
import 'package:cluemap/features/map/class/class_place_info.dart';

class MapPlace {
  /// Supabase の UUID
  final String id;

  /// Mapbox の ID
  final String mapboxId;

  /// Mapbox の座標
  final Point point;

  /// 緯度経度
  final LatLng latLng;

  /// 表示名（駅名・スポット名・地名など）
  final String name;

  /// カテゴリ（maki / category / 種別をまとめた文字列）
  final String category;

  /// サブタイトル（住所・エリア名など。なくてもよい））
  final String subTitle;

  /// Place の詳細情報 (null 許可にして、後から追加する)
  final PlaceInfo? placeInfo;

  MapPlace(
      {required this.id,
      required this.mapboxId,
      required this.point,
      required this.latLng,
      required this.name,
      required this.category,
      this.subTitle = '',
      this.placeInfo
  });
  
  factory MapPlace.fromPoint({
    required String id,
    required String mapboxId,
    required Point point,
    required String name,
    required String category,
    String subTitle = '',
  }) {
    return MapPlace(
      id: id,
      mapboxId: mapboxId,
      point: point,
      latLng: LatLng.fromPoint(point),
      name: name,
      category: category,
      subTitle: subTitle,
      placeInfo: null,
    );
  }
}