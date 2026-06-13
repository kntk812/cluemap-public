import 'package:cluemap/features/map/class/class_latlang.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/route_sheet_args.dart';

/// Builds a [RouteRequest] from the device origin and a destination [MapPlace].
///
/// [RouteMode.transit] is allowed on the request model; Mapbox-based clients
/// must reject it and use a transit provider instead.
RouteRequest buildRouteRequest({
  required LatLng origin,
  required MapPlace destination,
  required RouteMode mode,
}) {
  return RouteRequest(
    origin: origin,
    destination: destination.latLng,
    mode: mode,
  );
}

/// Same as [buildRouteRequest], using [RouteSheetArgs] from the place sheet.
RouteRequest buildRouteRequestFromSheetArgs({
  required RouteSheetArgs args,
  required RouteMode mode,
}) {
  return buildRouteRequest(
    origin: LatLng(
      latitude: args.originLatitude,
      longitude: args.originLongitude,
    ),
    destination: args.mapPlace,
    mode: mode,
  );
}
