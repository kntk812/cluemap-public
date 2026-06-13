import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Subset of `public.users` for profile header / AppBar (`handle`, `name`, `icon`).
class PublicUserSummary {
  const PublicUserSummary({
    required this.id,
    required this.handle,
    this.name,
    this.icon,
  });

  final String id;
  final String handle;
  final String? name;

  /// Storage object path for the avatar, if set.
  final String? icon;

  factory PublicUserSummary.fromRow(Map<String, dynamic> row) {
    return PublicUserSummary(
      id: row['id']?.toString() ?? '',
      handle: row['handle']?.toString() ?? '',
      name: row['name']?.toString(),
      icon: row['icon']?.toString(),
    );
  }
}

/// Loads one `public.users` row by primary key for any [userId] (RLS allows select for all).
///
/// Uses a non–auto-dispose [FutureProvider.family] so prefetch/read does not drop work
/// mid-flight (same rationale as `placePostsProvider` in the post feature).
final publicUserSummaryProvider =
    FutureProvider.family<PublicUserSummary?, String>((ref, userId) async {
  if (userId.isEmpty) return null;

  final data = await Supabase.instance.client
      .from('users')
      .select('id,handle,name,icon')
      .eq('id', userId)
      .maybeSingle();

  if (data == null) return null;
  final row = Map<String, dynamic>.from(data);
  return PublicUserSummary.fromRow(row);
});
