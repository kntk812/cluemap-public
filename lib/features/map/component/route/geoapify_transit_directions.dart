import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'package:cluemap/features/map/class/class_latlang.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/transit_directions_port.dart';

/// [TransitDirectionsPort] backed by [Geoapify Routing API](https://apidocs.geoapify.com/docs/routing/)
/// with `mode=transit`.
///
/// Requires `GEOAPIFY_API_KEY` in dotenv. Use [transitDirectionsPortProvider] so missing keys
/// are handled without instantiating this class.
class GeoapifyTransitDirections implements TransitDirectionsPort {
  GeoapifyTransitDirections();

  String get _apiKey => dotenv.env['GEOAPIFY_API_KEY'] ?? '';

  @override
  Future<List<RouteResult>> fetchRoutes(RouteRequest request) async {
    if (request.mode != RouteMode.transit) {
      throw ArgumentError.value(
        request.mode,
        'request.mode',
        'Geoapify transit expects RouteMode.transit',
      );
    }
    if (_apiKey.trim().isEmpty) {
      throw StateError('GEOAPIFY_API_KEY is not set');
    }

    final o = request.origin;
    final d = request.destination;
    final waypoints =
        '${o.latitude},${o.longitude}|${d.latitude},${d.longitude}';

    final uri = Uri.https(
      'api.geoapify.com',
      '/v1/routing',
      <String, String>{
        'waypoints': waypoints,
        'mode': 'transit',
        'format': 'json',
        'lang': 'ja',
        'details': 'instruction_details',
        'apiKey': _apiKey,
      },
    );

    final response = await http.get(uri);
    final body = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      final msg = _errorMessage(body) ??
          response.reasonPhrase ??
          'HTTP ${response.statusCode}';
      throw TransitDirectionsException(msg, statusCode: response.statusCode);
    }

    final results = body['results'] as List<dynamic>? ?? [];
    if (results.isEmpty) {
      throw TransitDirectionsException('No transit routes returned');
    }

    return results
        .map((raw) => _routeResultFromJson(request, raw as Map<String, dynamic>))
        .toList();
  }

  static String? _errorMessage(Map<String, dynamic> body) {
    final message = body['message'] as String?;
    if (message != null && message.isNotEmpty) return message;
    final error = body['error'] as String?;
    if (error != null && error.isNotEmpty) return error;
    return null;
  }

  static RouteResult _routeResultFromJson(
    RouteRequest request,
    Map<String, dynamic> route,
  ) {
    final distanceRaw = (route['distance'] as num?)?.toDouble();
    final timeSec = (route['time'] as num?)?.toDouble();
    if (distanceRaw == null || timeSec == null) {
      throw TransitDirectionsException('Malformed route: missing distance or time');
    }

    final units = route['distance_units'] as String? ?? 'Meters';
    final distanceMeters = units.toLowerCase() == 'miles'
        ? distanceRaw * 1609.34
        : distanceRaw;

    final legsRaw = route['legs'] as List<dynamic>? ?? [];
    final legs = legsRaw
        .map((raw) => _legFromJson(raw as Map<String, dynamic>))
        .toList();

    final mapStrokes = _mapStrokesFromRoute(route);

    return RouteResult(
      request: request,
      duration: Duration(milliseconds: (timeSec * 1000).round()),
      distanceMeters: distanceMeters,
      legs: legs.isEmpty ? [RouteLeg(steps: const [])] : legs,
      encodedPolyline: null,
      fareLabel: _fareLabel(route),
      mapStrokes: mapStrokes.isEmpty ? null : mapStrokes,
    );
  }

  static String? _fareLabel(Map<String, dynamic> route) {
    final props = route['properties'];
    if (props is Map<String, dynamic>) {
      final fare = props['fare'];
      if (fare is String && fare.trim().isNotEmpty) return fare.trim();
      if (fare is num) return fare.toString();
    }
    return null;
  }

  static RouteLeg _legFromJson(Map<String, dynamic> leg) {
    final stepsRaw = leg['steps'] as List<dynamic>? ?? [];
    final steps = stepsRaw
        .map((raw) => _stepFromJson(raw as Map<String, dynamic>))
        .toList();
    return RouteLeg(steps: steps);
  }

  static RouteStep _stepFromJson(Map<String, dynamic> step) {
    final distance = (step['distance'] as num?)?.toDouble();
    final timeSec = (step['time'] as num?)?.toDouble();
    final instruction = step['instruction'];
    final text = _instructionText(instruction);

    return RouteStep(
      instruction: text,
      distanceMeters: distance,
      duration: timeSec != null
          ? Duration(milliseconds: (timeSec * 1000).round())
          : null,
      maneuverType: instruction is Map<String, dynamic>
          ? instruction['type'] as String?
          : null,
    );
  }

  /// Builds walk vs onboard strokes from Geoapify `geometry` + step `from_index` /
  /// `to_index` (see Geoapify Routing API: “Get route steps geometry”).
  static List<RouteMapStroke> _mapStrokesFromRoute(Map<String, dynamic> route) {
    final geometry = route['geometry'];
    if (geometry is! List<dynamic> || geometry.isEmpty) {
      return const [];
    }

    final strokes = <RouteMapStroke>[];
    final legsRaw = route['legs'] as List<dynamic>? ?? [];

    for (var legIndex = 0; legIndex < legsRaw.length; legIndex++) {
      if (legIndex >= geometry.length) break;
      final leg = legsRaw[legIndex] as Map<String, dynamic>;
      final legPoints = _positionsFromGeometryLeg(geometry[legIndex]);
      if (legPoints.length < 2) continue;

      final stepsRaw = leg['steps'] as List<dynamic>? ?? [];
      for (final rawStep in stepsRaw) {
        final step = rawStep as Map<String, dynamic>;
        final from = (step['from_index'] as num?)?.toInt() ?? 0;
        final to = (step['to_index'] as num?)?.toInt() ?? 0;
        if (from > to) continue;
        if (from == to) continue;

        final endExclusive = (to + 1).clamp(0, legPoints.length);
        if (from >= endExclusive) continue;

        final slice = legPoints.sublist(from, endExclusive);
        if (slice.length < 2) continue;

        final ins = step['instruction'];
        final type = ins is Map<String, dynamic> ? ins['type'] as String? : null;
        final kind = _strokeKindForInstructionType(type);
        strokes.add(RouteMapStroke(kind: kind, points: slice));
      }
    }

    if (strokes.isNotEmpty) return strokes;
    return _fallbackMapStrokeFromGeometry(route);
  }

  static List<LatLng> _positionsFromGeometryLeg(Object? legGeometry) {
    if (legGeometry is! List<dynamic>) return const [];
    final out = <LatLng>[];
    for (final p in legGeometry) {
      if (p is! Map<String, dynamic>) continue;
      final lon = (p['lon'] as num?)?.toDouble();
      final lat = (p['lat'] as num?)?.toDouble();
      if (lon == null || lat == null) continue;
      out.add(LatLng(latitude: lat, longitude: lon));
    }
    return out;
  }

  static RouteMapStrokeKind _strokeKindForInstructionType(String? type) {
    switch (type) {
      case 'Transit':
      case 'TransitRemainOn':
        return RouteMapStrokeKind.transit;
      default:
        return RouteMapStrokeKind.walk;
    }
  }

  /// If step slicing yields nothing, still draw the full path as a single walk stroke.
  static List<RouteMapStroke> _fallbackMapStrokeFromGeometry(
    Map<String, dynamic> route,
  ) {
    final geometry = route['geometry'];
    if (geometry is! List<dynamic> || geometry.isEmpty) return const [];

    final all = <LatLng>[];
    for (final leg in geometry) {
      all.addAll(_positionsFromGeometryLeg(leg));
    }
    if (all.length < 2) return const [];
    return [RouteMapStroke(kind: RouteMapStrokeKind.walk, points: all)];
  }

  static String _instructionText(Object? instruction) {
    if (instruction is Map<String, dynamic>) {
      final text = instruction['text'] as String?;
      if (text != null && text.trim().isNotEmpty) return text.trim();
    }
    if (instruction is String && instruction.trim().isNotEmpty) {
      return instruction.trim();
    }
    return '';
  }
}
