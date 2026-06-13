import 'package:flutter/material.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/route_directions_service.dart';
import 'package:cluemap/features/map/component/route/route_preview_format.dart';
import 'package:cluemap/features/map/component/route/section_route_process.dart';
import 'package:cluemap/features/map/component/route/card_route_process.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class RouteTimelineCard extends StatelessWidget {
  final RouteResult? currentResult;
  final RouteDirectionsLoadFailure? failure;

  const RouteTimelineCard({
    super.key,
    required this.currentResult,
    required this.failure,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final outline = colorScheme.outline;

    final result = currentResult;
    final steps = result != null
        ? routeResultToProcessSteps(l10n, result)
        : <RouteProcessStep>[
            RouteProcessStep(
              distance: '—',
              directionSymbol: '→',
              instruction: failure != null
                  ? routeLoadErrorMessage(l10n, failure!.cause)
                  : l10n.route_directions,
            ),
          ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: outline.withValues(alpha: 0.5)),
      ),
      child: SectionRouteProcess(
        steps: steps,
        expandable: true,
        initiallyExpanded: false,
      ),
    );
  }
}
