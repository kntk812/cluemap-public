import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/shared/image/supabase_signed_url_repository.dart';

/// [flutter_cache_manager] / [CachedNetworkImage] 用の安定キー。
/// 署名付き URL はクエリが変わるため、キーに URL だけを使うと毎回キャッシュミスになりやすい。
String supabaseImageCacheKey(String bucket, String objectPath) {
  final p = objectPath.trim();
  if (p.isEmpty) return bucket;
  return '$bucket/$p';
}

/// Unified image widget for both local files (`path`) and Supabase Storage
/// objects (`supabasePath`).
///
/// - Local: renders via `Image.file(File(path))`
/// - Supabase: renders via signed URL generated from `supabasePath`
class UnifiedImage extends StatelessWidget {
  // `cached_network_image` uses `flutter_cache_manager` internally.
  // `flutter_cache_manager` defaults to an sqflite-backed metadata repository on
  // Android, which can crash when sqflite plugin is not registered.
  // We use JSON-based metadata to keep cache-first behavior without sqflite.
  static final BaseCacheManager _supabaseImageCacheManager = CacheManager(
    Config(
      'cluemap_supabase_image_cache',
      repo: JsonCacheInfoRepository(
        databaseName: 'cluemap_supabase_image_cache',
      ),
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 200,
    ),
  );

  /// Shared cache manager for Supabase images. Use for precaching to ensure
  /// the same cache is used as [UnifiedImage] and [ImageFromMultiImageFile].
  static BaseCacheManager get supabaseImageCacheManager => _supabaseImageCacheManager;

  const UnifiedImage({
    super.key,
    this.localPath,
    this.networkUrl,
    this.networkCacheKey,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  final String? localPath;
  final String? networkUrl;
  /// [networkUrl] が署名付きのとき、[supabaseImageCacheKey] を渡すとディスクキャッシュが安定する。
  final String? networkCacheKey;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    final resolvedLocalPath = localPath?.trim();
    final resolvedNetworkUrl = networkUrl?.trim();

    if (resolvedNetworkUrl != null && resolvedNetworkUrl.isNotEmpty) {
      Widget applySize(Widget child) {
        if (width == null && height == null) return child;
        return SizedBox(width: width, height: height, child: child);
      }

      return CachedNetworkImage(
        imageUrl: resolvedNetworkUrl,
        cacheKey: networkCacheKey,
        cacheManager: _supabaseImageCacheManager,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => applySize(
          placeholder ?? const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => applySize(
          errorWidget ?? const Center(child: Icon(Icons.broken_image_rounded)),
        ),
      );
    }

    if (resolvedLocalPath != null && resolvedLocalPath.isNotEmpty) {
      return Image.file(
        File(resolvedLocalPath),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            errorWidget ?? const Center(child: Icon(Icons.broken_image_rounded)),
      );
    }

    return errorWidget ?? const Center(child: Icon(Icons.broken_image_rounded));
  }
}

/// Convenience wrapper for rendering `MultiImageFile`.
class ImageFromMultiImageFile extends StatelessWidget {
  const ImageFromMultiImageFile({
    super.key,
    required this.image,
    this.bucket = 'post_images',
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  final MultiImageFile image;
  final String bucket;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    final resolvedSupabasePath = image.supabasePath.trim();
    if (resolvedSupabasePath.isNotEmpty) {
      Future<String> signedUrlFuture;
      try {
        signedUrlFuture = SupabaseSignedUrlRepository.signedUrl(
          objectPath: resolvedSupabasePath,
          bucket: bucket,
        );
      } catch (e) {
        return (width == null && height == null)
            ? (errorWidget ?? const Center(child: Icon(Icons.broken_image_rounded)))
            : SizedBox(
                width: width,
                height: height,
                child: errorWidget ?? const Center(child: Icon(Icons.broken_image_rounded)),
              );
      }

      Widget applySize(Widget child) {
        if (width == null && height == null) return child;
        return SizedBox(width: width, height: height, child: child);
      }

      return FutureBuilder<String>(
        future: signedUrlFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return applySize(
              placeholder ?? const Center(child: CircularProgressIndicator()),
            );
          }

          final url = snapshot.data;
          if (snapshot.hasError || url == null || url.isEmpty) {
            return applySize(
              errorWidget ?? const Center(child: Icon(Icons.broken_image_rounded)),
            );
          }

          return UnifiedImage(
            networkUrl: url,
            networkCacheKey: supabaseImageCacheKey(bucket, resolvedSupabasePath),
            fit: fit,
            width: width,
            height: height,
            placeholder: placeholder,
            errorWidget: errorWidget,
          );
        },
      );
    }

    return UnifiedImage(
      localPath: image.path,
      fit: fit,
      width: width,
      height: height,
      placeholder: placeholder,
      errorWidget: errorWidget,
    );
  }
}

