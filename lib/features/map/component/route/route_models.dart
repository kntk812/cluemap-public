import 'package:cluemap/features/map/class/class_latlang.dart';

/// Travel mode for routing (Mapbox driving/walking/cycling, transit APIs, etc.).
enum RouteMode {
  car,
  walk,
  bike,
  transit,
}

/// Input for a directions request (origin / destination / mode).
class RouteRequest {
  const RouteRequest({
    required this.origin,
    required this.destination,
    required this.mode,
  });

  final LatLng origin;
  final LatLng destination;
  final RouteMode mode;

  /// Key for short-lived in-memory cache (mode + rounded coordinates).
  String cacheKey({int decimalPlaces = 5}) {
    String round(double v) => v.toStringAsFixed(decimalPlaces);
    return '${mode.name}@${round(origin.latitude)},${round(origin.longitude)}'
        '->${round(destination.latitude)},${round(destination.longitude)}';
  }
}

/// One leg of a trip (e.g. a Mapbox leg or a single transit line segment).
class RouteLeg {
  const RouteLeg({
    required this.steps,
    this.summary,
  });

  final List<RouteStep> steps;

  /// Optional short label (e.g. road name or transit line name).
  final String? summary;
}

/// One maneuver along the path.
class RouteStep {
  const RouteStep({
    required this.instruction,
    this.distanceMeters,
    this.duration,
    this.maneuverType,
  });

  final String instruction;
  final double? distanceMeters;
  final Duration? duration;

  /// Provider-specific maneuver id (e.g. Mapbox maneuver type).
  final String? maneuverType;
}

/// Stroke kind for map overlay (Mapbox single path vs transit walk vs onboard).
enum RouteMapStrokeKind {
  /// Car / walk / bike preview (single themed path).
  profile,

  /// Walking / access / egress segments on a transit itinerary.
  walk,

  /// Onboard public transport (vehicle) segments.
  transit,
}

/// One drawable polyline for the route preview layer (map uses [kind] for color).
class RouteMapStroke {
  const RouteMapStroke({
    required this.kind,
    required this.points,
  });

  final RouteMapStrokeKind kind;

  /// At least two points for a visible line.
  final List<LatLng> points;
}

/// Normalized result from a directions or transit routing API.
class RouteResult {
  const RouteResult({
    required this.request,
    required this.duration,
    required this.distanceMeters,
    required this.legs,
    this.encodedPolyline,
    this.fareLabel,
    this.mapStrokes,
  });

  final RouteRequest request;
  final Duration duration;
  final double distanceMeters;
  final List<RouteLeg> legs;

  /// Encoded polyline when the provider returns one (e.g. Mapbox `geometry`).
  final String? encodedPolyline;

  /// Optional transit fare as display text (localized upstream if needed).
  final String? fareLabel;

  /// Optional map strokes (e.g. Geoapify transit: walk vs onboard). When null,
  /// [encodedPolyline] is used for the overlay where applicable.
  final List<RouteMapStroke>? mapStrokes;
}
