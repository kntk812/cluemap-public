import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

import 'posts_repository_utils.dart';

Future<void> createPostImpl({
  required SupabaseClient client,
  required Post post,
}) async {
  final userId = requireAuthUserId(client);
  final now = nowUtc();

  // posts テーブルに挿入
  final inserted = await client
      .from('posts')
      .insert({
        'user_id': userId,
        'content': post.content,
        'post_type': post.postType,
        'tags': post.tags,
        'post_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'rated_star': post.ratedStar,
      })
      .select('id')
      .single();

  final postId = inserted['id'] as String;

  // post_places に place 紐づけを挿入
  final placeIds = post.placeIds;
  if (placeIds != null && placeIds.isNotEmpty) {
    await client.from('post_places').insert(
          placeIds
              .map((placeId) => {
                    'post_id': postId,
                    'place_id': placeId,
                  })
              .toList(),
        );
  }

  await _uploadAndInsertPostImages(
    client: client,
    userId: userId,
    postId: postId,
    images: post.images,
  );
}

Future<void> _uploadAndInsertPostImages({
  required SupabaseClient client,
  required String userId,
  required String postId,
  required List<MultiImageFile> images,
}) async {
  // 画像があれば Storage(post_images) と post_images テーブルに保存
  for (final img in images) {
    // Supabase 未アップロードの場合のみアップロード（重複防止）
    final updated = await img.saveToSupabaseStorage(
      client: client,
      bucket: 'post_images',
      objectPath: '$userId/$postId/${img.id}', // パス形式: userId/postId/imageId
    );

    if (updated.supabasePath.isEmpty) {
      // ローカルファイルが無い・アップロード失敗などはスキップ
      continue;
    }

    // post_images テーブルにメタデータを保存
    await client.from('post_images').insert({
          'post_id': postId,
          'path': updated.supabasePath,
          'description': updated.description,
          'location': updated.location == null
              ? null
              : 'POINT(${updated.location!.longitude} ${updated.location!.latitude})',
          'taken_at': updated.takenAt?.toUtc().toIso8601String(),
          'display_order': 0,
        });
  }
}

