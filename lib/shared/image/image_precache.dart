import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:cluemap/shared/image/app_image.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/shared/image/supabase_signed_url_repository.dart';

/// Precaches post images so they load instantly when the user views or
/// swipes between images. Uses the same cache manager as [UnifiedImage].
///
/// Skips images with empty [MultiImageFile.supabasePath] (e.g. local-only).
///
/// [supabaseImageCacheKey] と [CachedNetworkImage.cacheKey] を揃え、署名 URL が
/// 変わっても同一オブジェクトとしてディスクキャッシュにヒットさせる。
Future<void> precachePostImages(
  BuildContext context,
  List<MultiImageFile> images, {
  String bucket = 'post_images',
}) async {
  final paths = images
      .where((img) => img.supabasePath.trim().isNotEmpty)
      .map((img) => img.supabasePath.trim())
      .toList();
  if (paths.isEmpty) return;

  final urls = await Future.wait(
    paths.map(
      (path) => SupabaseSignedUrlRepository.signedUrl(
        objectPath: path,
        bucket: bucket,
      ),
    ),
  );

  final pathUrlPairs = <({String path, String url})>[];
  for (var i = 0; i < paths.length; i++) {
    final u = urls[i];
    if (u.isNotEmpty) {
      pathUrlPairs.add((path: paths[i], url: u));
    }
  }

  final cacheManager = UnifiedImage.supabaseImageCacheManager;
  const batchSize = 4;

  for (var i = 0; i < pathUrlPairs.length; i += batchSize) {
    final batch = pathUrlPairs.skip(i).take(batchSize).toList();
    await Future.wait(
      batch.map((pair) async {
        if (!context.mounted) return;
        await precacheImage(
          CachedNetworkImageProvider(
            pair.url,
            cacheManager: cacheManager,
            cacheKey: supabaseImageCacheKey(bucket, pair.path),
          ),
          context,
        );
      }),
    );
  }
}
