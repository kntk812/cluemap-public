import 'package:cluemap/features/map/component/route/route_models.dart';

/// Thrown when a transit routing provider returns an error or unusable payload.
class TransitDirectionsException implements Exception {
  TransitDirectionsException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'TransitDirectionsException: $message';
}

/// Pluggable public-transit directions (Geoapify, HERE, Azure Maps, …).
abstract class TransitDirectionsPort {
  /// Returns one or more normalized transit routes (best route first when multiple exist).
  Future<List<RouteResult>> fetchRoutes(RouteRequest request);
}
