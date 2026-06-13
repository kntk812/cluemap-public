import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/map/component/route/route_directions_memory_cache.dart';
import 'package:cluemap/features/map/component/route/route_directions_service.dart';

final routeDirectionsMemoryCacheProvider =
    Provider<RouteDirectionsMemoryCache>((ref) {
  return RouteDirectionsMemoryCache();
});

final routeDirectionsServiceProvider = Provider<RouteDirectionsService>((ref) {
  return RouteDirectionsService(
    cache: ref.watch(routeDirectionsMemoryCacheProvider),
  );
});
