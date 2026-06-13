import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'package:cluemap/features/map/component/route/route_models.dart';

/// Thrown when the Mapbox Directions API returns an error or an empty route.
class MapboxDirectionsException implements Exception {
  MapboxDirectionsException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'MapboxDirectionsException: $message';
}

/// HTTP client for [Mapbox Directions API v5](https://docs.mapbox.com/api/navigation/directions/).
///
/// Supports [RouteMode.car], [RouteMode.walk], and [RouteMode.bike] only.
class MapboxDirectionsClient {
  MapboxDirectionsClient();

  String get _accessToken => dotenv.env['MAPBOX_PUBLIC_TOKEN'] ?? '';

  /// Mapbox path segment after `/directions/v5/mapbox/` (e.g. `driving-traffic`).
  static String profilePathSegment(RouteMode mode) {
    switch (mode) {
      case RouteMode.car:
        return 'driving-traffic';
      case RouteMode.walk:
        return 'walking';
      case RouteMode.bike:
        return 'cycling';
      case RouteMode.transit:
        throw UnsupportedError(
          'Mapbox Directions does not support transit; use a transit provider.',
        );
    }
  }

  /// Fetches a single route with encoded polyline, duration, distance, and steps.
  Future<RouteResult> fetchRoute(RouteRequest request) async {
    if (request.mode == RouteMode.transit) {
      throw UnsupportedError(
        'Mapbox Directions does not support transit; use a transit provider.',
      );
    }
    if (_accessToken.isEmpty) {
      throw StateError('MAPBOX_PUBLIC_TOKEN is not set');
    }

    final coords = _coordinatePath(request);
    final profile = profilePathSegment(request.mode);
    final uri = Uri.https(
      'api.mapbox.com',
      '/directions/v5/mapbox/$profile/$coords',
      <String, String>{
        'access_token': _accessToken,
        'geometries': 'polyline',
        'overview': 'full',
        'steps': 'true',
        'alternatives': 'false',
        'language': 'ja',
      },
    );

    final response = await http.get(uri);
    final body = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      final msg = body['message'] as String? ?? response.reasonPhrase ?? 'HTTP ${response.statusCode}';
      throw MapboxDirectionsException(msg, statusCode: response.statusCode);
    }

    final code = body['code'] as String?;
    if (code != null && code.toLowerCase() != 'ok') {
      final msg = body['message'] as String? ?? code;
      throw MapboxDirectionsException(msg, statusCode: response.statusCode);
    }

    final routes = body['routes'] as List<dynamic>? ?? [];
    if (routes.isEmpty) {
      throw MapboxDirectionsException('No routes returned');
    }

    final route = routes.first as Map<String, dynamic>;
    final distance = (route['distance'] as num?)?.toDouble();
    final durationSec = (route['duration'] as num?)?.toDouble();
    if (distance == null || durationSec == null) {
      throw MapboxDirectionsException('Malformed route: missing distance or duration');
    }

    final geometry = route['geometry'];
    final encodedPolyline = geometry is String ? geometry : null;

    final legsRaw = route['legs'] as List<dynamic>? ?? [];
    final legs = legsRaw.map((raw) => _legFromJson(raw as Map<String, dynamic>)).toList();

    return RouteResult(
      request: request,
      duration: Duration(milliseconds: (durationSec * 1000).round()),
      distanceMeters: distance,
      legs: legs,
      encodedPolyline: encodedPolyline,
    );
  }

  static String _coordinatePath(RouteRequest request) {
    final o = request.origin;
    final d = request.destination;
    return '${o.longitude},${o.latitude};${d.longitude},${d.latitude}';
  }

  static RouteLeg _legFromJson(Map<String, dynamic> leg) {
    final summary = leg['summary'] as String?;
    final stepsRaw = leg['steps'] as List<dynamic>? ?? [];
    final steps = stepsRaw.map((raw) => _stepFromJson(raw as Map<String, dynamic>)).toList();
    return RouteLeg(steps: steps, summary: summary);
  }

  static RouteStep _stepFromJson(Map<String, dynamic> step) {
    final distance = (step['distance'] as num?)?.toDouble();
    final durationSec = (step['duration'] as num?)?.toDouble();
    final maneuver = step['maneuver'] as Map<String, dynamic>?;
    final instruction = _instructionFromStep(step, maneuver);
    final maneuverType = maneuver?['type'] as String?;

    return RouteStep(
      instruction: instruction,
      distanceMeters: distance,
      duration: durationSec != null
          ? Duration(milliseconds: (durationSec * 1000).round())
          : null,
      maneuverType: maneuverType,
    );
  }

  static String _instructionFromStep(
    Map<String, dynamic> step,
    Map<String, dynamic>? maneuver,
  ) {
    final fromManeuver = maneuver?['instruction'];
    if (fromManeuver is String && fromManeuver.trim().isNotEmpty) {
      return fromManeuver.trim();
    }
    final name = step['name'] as String?;
    if (name != null && name.trim().isNotEmpty) {
      final type = maneuver?['type'] as String?;
      if (type != null && type.isNotEmpty) {
        return '$type · $name';
      }
      return name;
    }
    final type = maneuver?['type'] as String?;
    return type ?? '';
  }
}
