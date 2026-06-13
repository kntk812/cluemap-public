import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// One `public.profiles` row for read-only account profile tab.
class PublicProfileRow {
  const PublicProfileRow({
    required this.userId,
    required this.postsCount,
    required this.meetsCount,
    required this.followersCount,
    required this.profileData,
  });

  final String userId;
  final int postsCount;
  final int meetsCount;
  final int followersCount;

  /// Raw `profile_data` JSON object (may be empty).
  final Map<String, dynamic> profileData;

  factory PublicProfileRow.fromRow(String userId, Map<String, dynamic> row) {
    return PublicProfileRow(
      userId: userId,
      postsCount: _parseInt(row['posts_count']) ?? 0,
      meetsCount: _parseInt(row['meets_count']) ?? 0,
      followersCount: _parseInt(row['followers_count']) ?? 0,
      profileData: _coerceProfileData(row['profile_data']),
    );
  }

  /// When no DB row exists for [userId].
  factory PublicProfileRow.empty(String userId) => PublicProfileRow(
        userId: userId,
        postsCount: 0,
        meetsCount: 0,
        followersCount: 0,
        profileData: const {},
      );

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static Map<String, dynamic> _coerceProfileData(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map<String, dynamic>) {
      try {
        return Map<String, dynamic>.from(raw);
      } catch (e, st) {
        debugPrint('publicProfileProvider: profile_data copy failed: $e\n$st');
        return {};
      }
    }
    if (raw is Map) {
      try {
        return Map<String, dynamic>.from(
          raw.map((k, v) => MapEntry(k.toString(), v)),
        );
      } catch (e, st) {
        debugPrint('publicProfileProvider: profile_data coerce failed: $e\n$st');
        return {};
      }
    }
    debugPrint(
      'publicProfileProvider: profile_data unexpected type ${raw.runtimeType}',
    );
    return {};
  }
}

/// Loads `public.profiles` for [userId] when the profile tab watches this provider.
///
/// Uses a non–auto-dispose [FutureProvider.family] so in-flight work is not dropped
/// (same rationale as [publicUserSummaryProvider]).
final publicProfileProvider =
    FutureProvider.family<PublicProfileRow, String>((ref, userId) async {
  if (userId.isEmpty) return PublicProfileRow.empty('');

  final data = await Supabase.instance.client
      .from('profiles')
      .select('id,posts_count,meets_count,followers_count,profile_data')
      .eq('id', userId)
      .maybeSingle();

  if (data == null) {
    return PublicProfileRow.empty(userId);
  }

  final row = Map<String, dynamic>.from(data);
  return PublicProfileRow.fromRow(userId, row);
});
