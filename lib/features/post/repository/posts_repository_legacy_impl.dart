import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

import 'posts_repository_utils.dart';

Future<List<Post>> loadPostsByPlaceLegacyImpl({
  required SupabaseClient client,
  required String placeId,
}) async {
  final rows = await client
      .from('post_places')
      .select(
        'posts(id,user_id,content,post_type,tags,post_at,updated_at,rated_star)',
      )
      .eq('place_id', placeId);

  final List<Post> posts = [];
  final Set<String> postIds = {};
  final List<Map<String, dynamic>> postInfos = [];

  for (final row in rows as List) {
    final p = row['posts'] as Map<String, dynamic>?;
    if (p == null) continue;

    final tagsRaw = p['tags'];
    final tags = tagsRaw is List
        ? tagsRaw.map((e) => e.toString()).toList()
        : <String>[];

    final postId = p['id'] as String? ?? '';
    if (postId.isEmpty) continue;

    postIds.add(postId);
    postInfos.add({'post': p, 'tags': tags});
  }

  // 画像メタデータは N+1 を避けるためまとめて取得して後でグルーピングする
  final Map<String, List<Map<String, dynamic>>> imagesByPostId = {};
  if (postIds.isNotEmpty) {
    final imageRows = await client
        .from('post_images')
        .select('post_id,path,description,taken_at,display_order')
        .inFilter('post_id', postIds.toList());

    for (final row in imageRows as List) {
      final img = row as Map<String, dynamic>;
      final postId = img['post_id'] as String?;
      if (postId == null || postId.isEmpty) continue;
      (imagesByPostId[postId] ??= []).add(img);
    }
  }

  final userIds = <String>{};
  for (final info in postInfos) {
    final p = info['post'] as Map<String, dynamic>;
    final u = p['user_id'] as String? ?? '';
    if (u.isNotEmpty) userIds.add(u);
  }
  final usersById = await loadUsersByIds(client, userIds);

  for (final info in postInfos) {
    final p = info['post'] as Map<String, dynamic>;
    final postId = p['id'] as String? ?? '';
    if (postId.isEmpty) continue;

    final tags =
        (info['tags'] as List<dynamic>).map((e) => e.toString()).toList();

    final imageList = imagesByPostId[postId] ?? [];
    imageList.sort((a, b) {
      final ad = (a['display_order'] as num?)?.toInt() ?? 0;
      final bd = (b['display_order'] as num?)?.toInt() ?? 0;
      return ad.compareTo(bd);
    });

    final images = <MultiImageFile>[];
    for (var i = 0; i < imageList.length; i++) {
      final img = imageList[i];
      final path = img['path'] as String? ?? '';
      if (path.isEmpty) continue;

      images.add(
        MultiImageFile(
          id: 'img_${postId}_${i + 1}',
          supabasePath: path,
          path: '',
          description: img['description'] as String?,
          takenAt: parseNullableDateTime(img['taken_at'] as String? ?? ''),
        ),
      );
    }

    final uid = p['user_id'] as String? ?? '';
    posts.add(
      attachAuthorFromUserRow(
        Post(
          id: postId,
          userId: uid,
          postAt: parseDateTime(p['post_at'] as String? ?? ''),
          updateAt: parseDateTime(p['updated_at'] as String? ?? ''),
          postType: p['post_type'] as String? ?? 'text',
          placeIds: [placeId],
          ratedStar: (p['rated_star'] as num?)?.toDouble(),
          images: images,
          title: '', // タイトル列はまだ無いので空文字
          content: p['content'] as String? ?? '',
          tags: tags,
        ),
        usersById[uid],
      ),
    );
  }

  return posts;
}

