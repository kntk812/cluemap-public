import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

import 'posts_repository_models.dart';
import 'posts_repository_utils.dart';

Future<MonthlyPostsPage> loadLatestPostsByPlaceMonthlyImpl({
  required SupabaseClient client,
  required String placeId,
}) {
  return _loadMonthlyPostsPageImpl(
    client: client,
    placeId: placeId,
    beforeYearMonthExclusive: null,
  );
}

Future<MonthlyPostsPage> loadPreviousPostsByPlaceMonthlyImpl({
  required SupabaseClient client,
  required String placeId,
  required int cursorYearMonth,
}) {
  return _loadMonthlyPostsPageImpl(
    client: client,
    placeId: placeId,
    beforeYearMonthExclusive: cursorYearMonth,
  );
}

Future<MonthlyPostsPage> _loadMonthlyPostsPageImpl({
  required SupabaseClient client,
  required String placeId,
  int? beforeYearMonthExclusive,
}) async {
  await _ensurePlaceInfosExistsImpl(client: client, placeId: placeId);

  final row = beforeYearMonthExclusive == null
      ? await client
          .from('place_monthly_posts')
          .select('year_month,post_ids')
          .eq('place_id', placeId)
          .order('year_month', ascending: false)
          .limit(1)
          .maybeSingle()
      : await client
          .from('place_monthly_posts')
          .select('year_month,post_ids')
          .eq('place_id', placeId)
          .lt('year_month', beforeYearMonthExclusive)
          .order('year_month', ascending: false)
          .limit(1)
          .maybeSingle();

  if (row == null) {
    return const MonthlyPostsPage(
      yearMonth: null,
      posts: [],
      hasMore: false,
    );
  }

  final yearMonth = (row['year_month'] as num?)?.toInt();
  final postIds = parsePostIds(row['post_ids']);

  final posts = await _buildPostsFromPostIdsImpl(
    client: client,
    placeId: placeId,
    postIds: postIds,
  );

  final hasMore = yearMonth == null
      ? false
      : await client
          .from('place_monthly_posts')
          .select('year_month')
          .eq('place_id', placeId)
          .lt('year_month', yearMonth)
          .limit(1)
          .maybeSingle() !=
          null;

  return MonthlyPostsPage(
    yearMonth: yearMonth,
    posts: posts,
    hasMore: hasMore,
  );
}

Future<void> _ensurePlaceInfosExistsImpl({
  required SupabaseClient client,
  required String placeId,
}) async {
  // Foreign key exists check (place_infos.place_id -> places.id).
  final placeRow = await client
      .from('places')
      .select('id')
      .eq('id', placeId)
      .limit(1)
      .maybeSingle();
  if (placeRow == null) {
    throw StateError('place not found: placeId=$placeId');
  }

  final existing = await client
      .from('place_infos')
      .select('place_id')
      .eq('place_id', placeId)
      .limit(1)
      .maybeSingle();
  if (existing != null) return;

  // Rely on defaults for numeric/json columns.
  await client
      .from('place_infos')
      .insert({'place_id': placeId})
      .select('place_id')
      .single();
}

Future<List<Post>> _buildPostsFromPostIdsImpl({
  required SupabaseClient client,
  required String placeId,
  required List<String> postIds,
}) async {
  if (postIds.isEmpty) return [];

  final postsRows = await client
      .from('posts')
      .select('id,user_id,content,post_type,tags,post_at,updated_at,rated_star')
      .inFilter('id', postIds);

  final Map<String, Map<String, dynamic>> postById = {};
  for (final row in postsRows as List) {
    final p = row as Map<String, dynamic>;
    final postId = p['id'] as String?;
    if (postId == null || postId.isEmpty) continue;
    postById[postId] = p;
  }

  // 画像メタデータは N+1 を避けるためまとめて取得して後でグルーピングする
  final Map<String, List<Map<String, dynamic>>> imagesByPostId = {};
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

  // Keep stable ordering: by post_at desc.
  final sortedPostRows = postById.values.toList()
    ..sort((a, b) {
      final ad = parseDateTime(a['post_at']).millisecondsSinceEpoch;
      final bd = parseDateTime(b['post_at']).millisecondsSinceEpoch;
      return bd.compareTo(ad);
    });

  final userIds = <String>{};
  for (final r in sortedPostRows) {
    final u = r['user_id'] as String? ?? '';
    if (u.isNotEmpty) userIds.add(u);
  }
  final usersById = await loadUsersByIds(client, userIds);

  final posts = <Post>[];
  for (final postRow in sortedPostRows) {
    final postId = postRow['id'] as String?;
    if (postId == null || postId.isEmpty) continue;

    final images = _buildMonthlyImagesForPost(
      postId: postId,
      imageRows: imagesByPostId[postId] ?? [],
    );

    posts.add(
      _buildPostFromMonthlyRow(
        placeId: placeId,
        postRow: postRow,
        images: images,
        usersById: usersById,
      ),
    );
  }

  return posts;
}

List<MultiImageFile> _buildMonthlyImagesForPost({
  required String postId,
  required List<Map<String, dynamic>> imageRows,
}) {
  final rows = imageRows.toList();
  rows.sort((a, b) {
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

Post _buildPostFromMonthlyRow({
  required String placeId,
  required Map<String, dynamic> postRow,
  required List<MultiImageFile> images,
  required Map<String, Map<String, dynamic>> usersById,
}) {
  final postId = postRow['id'] as String?;
  if (postId == null || postId.isEmpty) {
    throw StateError('Invalid post row: missing id.');
  }

  final uid = postRow['user_id'] as String? ?? '';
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
    usersById[uid],
  );
}

