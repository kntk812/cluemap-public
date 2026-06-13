import 'package:cluemap/features/map/component/route/card_route_process.dart';
import 'package:cluemap/features/map/component/route/mapbox_directions_client.dart';
import 'package:cluemap/features/map/component/route/route_directions_exceptions.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/transit_directions_port.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

String formatRouteDurationLine(AppLocalizations l10n, Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60);
  if (hours > 0) {
    return l10n.route_durationHoursMinutes(hours, minutes);
  }
  final m = d.inMinutes;
  return l10n.route_durationMinutes(m < 1 ? 1 : m);
}

String formatRouteDistanceLine(AppLocalizations l10n, double meters) {
  if (meters >= 1000) {
    return l10n.route_distanceKilometers((meters / 1000).toStringAsFixed(1));
  }
  return l10n.route_distanceMeters(meters.round());
}

String routeLoadErrorMessage(AppLocalizations l10n, Object cause) {
  if (cause is TransitDirectionsNotConfiguredException) {
    return l10n.route_transitNotConfigured;
  }
  if (cause is MapboxDirectionsException) return cause.message;
  if (cause is TransitDirectionsException) return cause.message;
  return l10n.route_loadFailed;
}

/// Maps a normalized [RouteResult] into UI [RouteProcessStep]s.
List<RouteProcessStep> routeResultToProcessSteps(
  AppLocalizations l10n,
  RouteResult result,
) {
  final out = <RouteProcessStep>[];
  for (final leg in result.legs) {
    for (final s in leg.steps) {
      final dist = s.distanceMeters != null
          ? formatRouteDistanceLine(l10n, s.distanceMeters!)
          : '—';
      out.add(
        RouteProcessStep(
          distance: dist,
          directionSymbol: '→',
          instruction: s.instruction,
        ),
      );
    }
  }
  if (out.isEmpty) {
    return [
      RouteProcessStep(
        distance: '—',
        directionSymbol: '→',
        instruction: l10n.route_stepEmpty,
      ),
    ];
  }
  return out;
}
