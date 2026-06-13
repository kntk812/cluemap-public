import 'package:cluemap/features/map/component/route/route_models.dart';

/// Ensures [RouteResult] is safe for UI: non-empty instructions, at least one leg/step.
RouteResult normalizeRouteResult(
  RouteResult result, {
  required String emptyStepLabel,
}) {
  final legs = result.legs.map((leg) {
    final steps = leg.steps
        .map(
          (s) => RouteStep(
            instruction: _trimOrFallback(s.instruction, emptyStepLabel),
            distanceMeters: s.distanceMeters,
            duration: s.duration,
            maneuverType: s.maneuverType,
          ),
        )
        .toList();
    if (steps.isEmpty) {
      return RouteLeg(
        steps: [RouteStep(instruction: emptyStepLabel)],
        summary: leg.summary,
      );
    }
    return RouteLeg(steps: steps, summary: leg.summary);
  }).toList();

  if (legs.isEmpty) {
    return RouteResult(
      request: result.request,
      duration: result.duration,
      distanceMeters: result.distanceMeters,
      legs: [
        RouteLeg(
          steps: [RouteStep(instruction: emptyStepLabel)],
        ),
      ],
      encodedPolyline: result.encodedPolyline,
      fareLabel: result.fareLabel,
      mapStrokes: result.mapStrokes,
    );
  }

  return RouteResult(
    request: result.request,
    duration: result.duration,
    distanceMeters: result.distanceMeters,
    legs: legs,
    encodedPolyline: result.encodedPolyline,
    fareLabel: result.fareLabel,
    mapStrokes: result.mapStrokes,
  );
}

String _trimOrFallback(String text, String fallback) {
  final t = text.trim();
  return t.isEmpty ? fallback : t;
}
