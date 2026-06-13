import 'package:flutter/material.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/route_directions_service.dart';
import 'package:cluemap/features/map/component/route/route_preview_format.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class RouteErrorPanel extends StatelessWidget {
  final bool loading;
  final RouteMode mode;
  final RouteDirectionsLoadFailure? failure;
  final VoidCallback onRetry;
  final ValueChanged<RouteMode> onModeSelected;
  final VoidCallback onOpenExternalMaps;

  const RouteErrorPanel({
    super.key,
    required this.loading,
    required this.mode,
    required this.failure,
    required this.onRetry,
    required this.onModeSelected,
    required this.onOpenExternalMaps,
  });

  String _modeShortLabel(AppLocalizations l10n, RouteMode m) {
    return switch (m) {
      RouteMode.car => l10n.route_car,
      RouteMode.walk => l10n.route_walk,
      RouteMode.bike => l10n.route_bike,
      RouteMode.transit => l10n.route_transit,
    };
  }

  @override
  Widget build(BuildContext context) {
    final failureData = failure;
    if (failureData == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final msg = routeLoadErrorMessage(l10n, failureData.cause);
    final onSurface = colorScheme.onSurface;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              msg,
              style: textTheme.bodyMedium?.copyWith(color: onSurface),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: loading ? null : onRetry,
                  child: Text(l10n.route_retry),
                ),
                if (failureData.suggestedModes.isNotEmpty)
                  Text(
                    l10n.route_tryAnotherMode,
                    style: textTheme.labelMedium?.copyWith(
                      color: onSurfaceVariant,
                    ),
                  ),
                ...failureData.suggestedModes.map(
                  (m) => ActionChip(
                    label: Text(_modeShortLabel(l10n, m)),
                    onPressed: loading
                        ? null
                        : () {
                            onModeSelected(m);
                          },
                  ),
                ),
                TextButton(
                  onPressed: onOpenExternalMaps,
                  child: Text(l10n.route_openInExternalMaps),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
