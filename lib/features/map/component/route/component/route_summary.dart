import 'package:flutter/material.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/route_directions_service.dart';
import 'package:cluemap/features/map/component/route/route_preview_format.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class RouteSummary extends StatelessWidget {
  final bool loading;
  final RouteResult? currentResult;
  final RouteDirectionsLoadFailure? failure;

  const RouteSummary({
    super.key,
    required this.loading,
    required this.currentResult,
    required this.failure,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final onSurface = colorScheme.onSurface;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    if (loading && currentResult == null && failure == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colorScheme.primary,
            ),
          ),
        ),
      );
    }

    final result = currentResult;
    if (result == null) {
      return const SizedBox.shrink();
    }

    final line1 = formatRouteDurationLine(l10n, result.duration);
    final line2 = formatRouteDistanceLine(l10n, result.distanceMeters);
    final fare = result.fareLabel;

    String? heuristicTag;
    if (result.request.mode == RouteMode.bike) {
      if (result.distanceMeters > 5000) {
        heuristicTag = '長距離・体力が必要かも';
      } else {
        heuristicTag = 'サイクリングに適した距離';
      }
    } else if (result.request.mode == RouteMode.walk) {
      if (result.distanceMeters > 3000) {
        heuristicTag = '歩きやすい靴がおすすめ';
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            line1,
            style: textTheme.bodyLarge?.copyWith(
              color: onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                fare != null && fare.isNotEmpty ? '$line2 · $fare' : line2,
                style: textTheme.bodyMedium?.copyWith(color: onSurfaceVariant),
              ),
              if (heuristicTag != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    heuristicTag,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
