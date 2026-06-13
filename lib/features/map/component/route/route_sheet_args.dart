import 'package:cluemap/features/map/class/class_place.dart';

/// Arguments for the home stack route sheet when opened from the place sheet.
///
/// [originLatitude] / [originLongitude] are the route start (device position).
class RouteSheetArgs {
  const RouteSheetArgs({
    required this.mapPlace,
    required this.originLatitude,
    required this.originLongitude,
  });

  final MapPlace mapPlace;
  final double originLatitude;
  final double originLongitude;
}
