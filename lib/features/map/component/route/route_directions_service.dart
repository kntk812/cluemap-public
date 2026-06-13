import 'package:cluemap/features/map/component/route/mapbox_directions_client.dart';
import 'package:cluemap/features/map/component/route/route_directions_exceptions.dart';
import 'package:cluemap/features/map/component/route/route_directions_memory_cache.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/route_result_normalize.dart';
import 'package:cluemap/features/map/component/route/transit_directions_port.dart';

sealed class RouteDirectionsLoadResult {}

/// Successful load (possibly from [RouteDirectionsMemoryCache]).
final class RouteDirectionsLoadSuccess extends RouteDirectionsLoadResult {
  RouteDirectionsLoadSuccess(this.result, {required this.fromCache});

  final RouteResult result;
  final bool fromCache;
}

/// Failed load with modes worth trying next (excluding the failed mode when appropriate).
final class RouteDirectionsLoadFailure extends RouteDirectionsLoadResult {
  RouteDirectionsLoadFailure(this.cause, {required this.suggestedModes});

  final Object cause;
  final List<RouteMode> suggestedModes;
}

/// Mapbox + optional transit, with normalization and short-lived caching.
class RouteDirectionsService {
  RouteDirectionsService({
    MapboxDirectionsClient? mapbox,
    RouteDirectionsMemoryCache? cache,
  })  : _mapbox = mapbox ?? MapboxDirectionsClient(),
        _cache = cache ?? RouteDirectionsMemoryCache();

  final MapboxDirectionsClient _mapbox;
  final RouteDirectionsMemoryCache _cache;

  /// Loads a route for [request], using cache unless [forceRefresh] is true.
  Future<RouteDirectionsLoadResult> load({
    required RouteRequest request,
    required TransitDirectionsPort? transitPort,
    required String emptyStepLabel,
    bool forceRefresh = false,
  }) async {
    final key = request.cacheKey();
    if (!forceRefresh) {
      final cached = _cache.get(key);
      if (cached != null) {
        return RouteDirectionsLoadSuccess(cached, fromCache: true);
      }
    } else {
      _cache.remove(key);
    }

    if (request.mode == RouteMode.transit && transitPort == null) {
      return RouteDirectionsLoadFailure(
        TransitDirectionsNotConfiguredException(),
        suggestedModes: _suggestedModes(
          failed: request.mode,
          transitAvailable: false,
        ),
      );
    }

    try {
      final RouteResult raw;
      if (request.mode == RouteMode.transit) {
        final list = await transitPort!.fetchRoutes(request);
        if (list.isEmpty) {
          return RouteDirectionsLoadFailure(
            TransitDirectionsException('No transit routes returned'),
            suggestedModes: _suggestedModes(
              failed: request.mode,
              transitAvailable: true,
            ),
          );
        }
        raw = list.first;
      } else {
        raw = await _mapbox.fetchRoute(request);
      }

      final normalized = normalizeRouteResult(
        raw,
        emptyStepLabel: emptyStepLabel,
      );
      _cache.put(key, normalized);
      return RouteDirectionsLoadSuccess(normalized, fromCache: false);
    } on Object catch (e) {
      return RouteDirectionsLoadFailure(
        e,
        suggestedModes: _suggestedModes(
          failed: request.mode,
          transitAvailable: transitPort != null,
        ),
      );
    }
  }

  /// Prefer walking / cycling alternatives, then driving, then transit when available.
  List<RouteMode> _suggestedModes({
    required RouteMode failed,
    required bool transitAvailable,
  }) {
    const order = <RouteMode>[
      RouteMode.walk,
      RouteMode.bike,
      RouteMode.car,
      RouteMode.transit,
    ];
    return [
      for (final m in order)
        if (m != failed && (m != RouteMode.transit || transitAvailable)) m,
    ];
  }
}
