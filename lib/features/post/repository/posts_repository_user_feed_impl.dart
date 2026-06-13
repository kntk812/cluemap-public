import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

import 'posts_repository_utils.dart';

/// Loads a user's posts (newest first) with image metadata batched via
/// `post_images`, mirroring [loadPostsByPlaceLegacyImpl] / monthly assembly.
///
/// Returns only posts that have at least one image with a non-empty storage
/// [path] (text-only posts are omitted).
Future<List<Post>> loadPostsWithImagesForUserImpl({
  required SupabaseClient client,
  required String userId,
}) async {
  if (userId.isEmpty) return [];

  final postsRows = await client
      .from('posts')
      .select('id,user_id,content,post_type,tags,post_at,updated_at,rated_star')
      .eq('user_id', userId)
      .order('post_at', ascending: false);

  final List<Map<String, dynamic>> postInfos = [];
  final postIds = <String>[];

  for (final row in postsRows as List) {
    final p = row as Map<String, dynamic>;
    final postId = p['id'] as String? ?? '';
    if (postId.isEmpty) continue;
    postIds.add(postId);
    postInfos.add(p);
  }

  final Map<String, List<Map<String, dynamic>>> imagesByPostId = {};
  if (postIds.isNotEmpty) {
    final imageRows = await client
        .from('post_images')
        .select('post_id,path,description,taken_at,display_order')
        .inFilter('post_id', postIds);

    for (final row in imageRows as List) {
      final img = row as Map<String, dynamic>;
      final postId = img['post_id'] as String?;
      if (postId == null || postId.isEmpty) continue;
      (imagesByPostId[postId] ??= []).add(img);
    }
  }

  final usersById =
      postInfos.isEmpty ? <String, Map<String, dynamic>>{} : await loadUsersByIds(client, {userId});

  final posts = <Post>[];
  for (final p in postInfos) {
    final postId = p['id'] as String? ?? '';
    if (postId.isEmpty) continue;

    final images = _buildImagesForPost(
      postId: postId,
      imageRows: imagesByPostId[postId] ?? [],
    );
    if (images.isEmpty) continue;

    final uid = p['user_id'] as String? ?? '';
    posts.add(
      attachAuthorFromUserRow(
        Post(
          id: postId,
          userId: uid,
          postAt: parseDateTime(p['post_at']),
          updateAt: parseDateTime(p['updated_at']),
          postType: p['post_type'] as String? ?? 'text',
          placeIds: null,
          ratedStar: (p['rated_star'] as num?)?.toDouble(),
          images: images,
          title: '',
          content: p['content'] as String? ?? '',
          tags: parseTags(p['tags']),
        ),
        usersById[uid],
      ),
    );
  }

  return posts;
}

List<MultiImageFile> _buildImagesForPost({
  required String postId,
  required List<Map<String, dynamic>> imageRows,
}) {
  final rows = imageRows.toList()
    ..sort((a, b) {
      final ad = (a['display_order'] as num?)?.toInt() ?? 0;
      final bd = (b['display_order'] as num?)?.toInt() ?? 0;
      return ad.compareTo(bd);
    });

  final images = <MultiImageFile>[];
  for (var i = 0; i < rows.length; i++) {
    final img = rows[i];
    final path = img['path'] as String? ?? '';
    if (path.isEmpty) continue;

    images.add(
      MultiImageFile(
        id: 'img_${postId}_${i + 1}',
        supabasePath: path,
        path: '',
        description: img['description'] as String?,
        takenAt: parseNullableDateTime(img['taken_at']),
      ),
    );
  }

  return images;
}
