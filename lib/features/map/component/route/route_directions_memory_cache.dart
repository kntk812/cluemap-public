import 'package:cluemap/features/map/component/route/route_models.dart';

/// Short-lived in-memory cache for [RouteResult] keyed by [RouteRequest.cacheKey].
///
/// Evicts oldest entries when [maxEntries] is exceeded; entries older than [ttl]
/// are treated as missing.
class RouteDirectionsMemoryCache {
  RouteDirectionsMemoryCache({
    this.ttl = const Duration(minutes: 5),
    this.maxEntries = 32,
  });

  final Duration ttl;
  final int maxEntries;

  final Map<String, _CacheEntry> _map = {};
  final List<String> _insertionOrder = [];

  RouteResult? get(String key) {
    final entry = _map[key];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _removeKey(key);
      return null;
    }
    return entry.result;
  }

  void put(String key, RouteResult result) {
    if (_map.containsKey(key)) {
      _removeKey(key);
    }
    while (_insertionOrder.length >= maxEntries) {
      final oldest = _insertionOrder.removeAt(0);
      _map.remove(oldest);
    }
    _insertionOrder.add(key);
    _map[key] = _CacheEntry(result, DateTime.now());
  }

  void remove(String key) => _removeKey(key);

  void _removeKey(String key) {
    _map.remove(key);
    _insertionOrder.remove(key);
  }

  void clear() {
    _map.clear();
    _insertionOrder.clear();
  }
}

class _CacheEntry {
  _CacheEntry(this.result, this.insertedAt);

  final RouteResult result;
  final DateTime insertedAt;
}
