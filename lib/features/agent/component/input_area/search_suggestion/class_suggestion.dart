import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_symbols_icons/symbols.dart';

enum SuggestionSource {
  mapbox, // 公式スポット
  supabase, // 独自データ（「明治神宮 デート」など）
  history, // ユーザーの過去の検索
  favorite // お気に入り
}

class SearchSuggestion {
  final String id; // Mapbox ID または SupabaseのUUID
  final String title; // 表示名（例：明治神宮）
  final String? subTitle; // 補足情報（例：東京都渋谷区... または "デートに最適！"）
  final double? lat; // 緯度
  final double? lng; // 経度
  final SuggestionSource source; // データソースの判別
  final List<String> tags; // カテゴリやタグ（cafe, park等）
  final String imageIconPath; // 画像のアイコンパス (画像があればこっちを使う)
  final IconData icon; // ソースごとにアイコンを変える場合に使用

  SearchSuggestion({
    required this.id,
    required this.title,
    this.subTitle,
    this.lat = 0.0,
    this.lng = 0.0,
    required this.source,
    this.tags = const [],
    this.imageIconPath = '',
    this.icon = Symbols.short_text_rounded,
  });

  /// 指定された位置からの距離を計算し、フォーマットされた文字列（km または m）を返す
  /// 緯度経度が設定されていない場合は null を返す
  String? formatDistance(Position? currentPosition) {
    if (currentPosition == null ||
        lat == null ||
        lng == null ||
        lat == 0.0 ||
        lng == 0.0) {
      return null;
    }

    final distanceInMeters = Geolocator.distanceBetween(
      currentPosition.latitude,
      currentPosition.longitude,
      lat!,
      lng!,
    );

    if (distanceInMeters >= 1000) {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)} km';
    } else {
      return '${distanceInMeters.round()} m';
    }
  }

  /// 現在地からの距離を非同期で取得する（互換性のために維持）
  Future<String?> getDistanceString() async {
    try {
      Position? currentPosition = await Geolocator.getLastKnownPosition();
      currentPosition ??= await Geolocator.getCurrentPosition();
      return formatDistance(currentPosition);
    } catch (_) {
      return null;
    }
  }
}
