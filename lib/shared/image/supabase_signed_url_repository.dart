import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository-side signed URL provider with in-memory TTL cache.
///
/// - UI widgets should only consume the resulting URL.
/// - This avoids repeated `createSignedUrl` calls during rebuilds.
class SupabaseSignedUrlRepository {
  SupabaseSignedUrlRepository._();

  static const Duration defaultTtl = Duration(hours: 1);
  static const Duration refreshBeforeExpiry = Duration(minutes: 1);

  static final Map<String, _CacheEntry> _cache = {};

  static Future<String> signedUrl({
    required String objectPath,
    required String bucket,
    Duration ttl = defaultTtl,
  }) {
    final ttlSeconds = ttl.inSeconds;
    final safeTtlSeconds = ttlSeconds <= 0 ? 1 : ttlSeconds;
    final cacheKey = '$bucket::$objectPath::$safeTtlSeconds';

    final now = DateTime.now();
    final entry = _cache[cacheKey];
    if (entry != null) {
      final elapsed = now.difference(entry.createdAt);
      final validFor = ttl - refreshBeforeExpiry;
      if (elapsed < validFor) {
        return entry.future;
      }
    }

    final future = Supabase.instance.client.storage
        .from(bucket)
        .createSignedUrl(objectPath, safeTtlSeconds);

    // If signed URL generation fails, remove cache to allow retry later.
    final guardedFuture = future.catchError((e) {
      _cache.remove(cacheKey);
      throw e;
    });

    _cache[cacheKey] = _CacheEntry(future: guardedFuture, createdAt: now);
    return guardedFuture;
  }
}

class _CacheEntry {
  _CacheEntry({
    required this.future,
    required this.createdAt,
  });

  final Future<String> future;
  final DateTime createdAt;
}

