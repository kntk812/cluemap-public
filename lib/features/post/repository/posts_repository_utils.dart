import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

import 'posts_repository_models.dart';

String requireAuthUserId(SupabaseClient client) {
  final userId = client.auth.currentUser?.id;
  if (userId == null || userId.isEmpty) {
    throw PostsRepositoryAuthException('ログインが必要です。');
  }
  return userId;
}

DateTime nowUtc() => DateTime.now().toUtc();

DateTime parseDateTime(dynamic value) {
  if (value is DateTime) return value;
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.now();
  }
  return DateTime.now();
}

DateTime? parseNullableDateTime(dynamic value) {
  if (value is DateTime) return value;
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}

List<String> parseTags(dynamic tagsRaw) {
  if (tagsRaw is List) {
    return tagsRaw.map((e) => e.toString()).toList();
  }
  return <String>[];
}

List<String> parsePostIds(dynamic postIdsRaw) {
  final postIds = <String>[];
  if (postIdsRaw is List) {
    for (final id in postIdsRaw) {
      final str = id?.toString() ?? '';
      if (str.isEmpty) continue;
      postIds.add(str);
    }
  }
  return postIds;
}

/// Loads `public.users` rows for card author display (`name`, `handle`, `icon`).
Future<Map<String, Map<String, dynamic>>> loadUsersByIds(
  SupabaseClient client,
  Set<String> userIds,
) async {
  if (userIds.isEmpty) return {};
  final idList = userIds.toList();
  final rows = await client
      .from('users')
      .select('id,name,handle,icon')
      .inFilter('id', idList);

  final out = <String, Map<String, dynamic>>{};
  for (final row in rows as List) {
    final m = Map<String, dynamic>.from(row as Map);
    final id = m['id']?.toString() ?? '';
    if (id.isEmpty) continue;
    out[id] = m;
  }
  return out;
}

String? _trimmedNonEmpty(String? s) {
  if (s == null) return null;
  final t = s.trim();
  return t.isEmpty ? null : t;
}

/// Merges `users` row fields into [post] for UI (no-op if [userRow] is null).
Post attachAuthorFromUserRow(Post post, Map<String, dynamic>? userRow) {
  if (userRow == null) return post;
  final name = _trimmedNonEmpty(userRow['name']?.toString());
  final handle = _trimmedNonEmpty(userRow['handle']?.toString());
  final icon = _trimmedNonEmpty(userRow['icon']?.toString());
  return post.copyWith(
    authorName: name,
    authorHandle: handle,
    authorIconPath: icon,
  );
}

// Small adapter to reduce duplication when moving logic out of the repository.
Post buildMonthlyPostFromRow({
  required String placeId,
  required Map<String, dynamic> postRow,
  required List<MultiImageFile> images,
  Map<String, Map<String, dynamic>>? usersById,
}) {
  final postId = postRow['id'] as String?;
  if (postId == null || postId.isEmpty) {
    throw StateError('Invalid post row: missing id.');
  }

  final uid = postRow['user_id'] as String? ?? '';
  final userRow = usersById?[uid];

  return attachAuthorFromUserRow(
    Post(
      id: postId,
      userId: uid,
      postAt: parseDateTime(postRow['post_at']),
      updateAt: parseDateTime(postRow['updated_at']),
      postType: postRow['post_type'] as String? ?? 'text',
      placeIds: [placeId],
      ratedStar: (postRow['rated_star'] as num?)?.toDouble(),
      images: images,
      title: '',
      content: postRow['content'] as String? ?? '',
      tags: parseTags(postRow['tags']),
    ),
    userRow,
  );
}

