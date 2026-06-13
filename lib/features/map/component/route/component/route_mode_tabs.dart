import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';

class RouteModeTabs extends StatelessWidget {
  final RouteMode currentMode;
  final ValueChanged<RouteMode> onModeSelected;
  final bool transitAvailable;
  final Map<RouteMode, String> tabDurationByMode;

  const RouteModeTabs({
    super.key,
    required this.currentMode,
    required this.onModeSelected,
    required this.transitAvailable,
    required this.tabDurationByMode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final onSurface = colorScheme.onSurface;
    final outline = colorScheme.outline;

    final tabs = [
      (RouteMode.car, Symbols.directions_car_rounded),
      (RouteMode.walk, Symbols.directions_walk_rounded),
      (RouteMode.bike, Symbols.directions_bike_rounded),
      (RouteMode.transit, Symbols.train_rounded),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: tabs.map((t) {
          final mode = t.$1;
          final selected = currentMode == mode;
          final disabled = mode == RouteMode.transit && !transitAvailable;
          final durationText = tabDurationByMode[mode] ?? '—';
          
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Opacity(
              opacity: disabled ? 0.45 : 1,
              child: OutlinedButton.icon(
                onPressed: disabled
                    ? null
                    : () {
                        onModeSelected(mode);
                      },
                style: OutlinedButton.styleFrom(
                  backgroundColor:
                      selected ? colorScheme.surfaceContainerLowest : null,
                  side: BorderSide(
                    color: selected ? outline : outline.withValues(alpha: 0.6),
                    width: selected ? 2 : 1,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                icon: Icon(t.$2, size: 20, color: onSurface),
                label: Text(
                  durationText,
                  style: textTheme.bodyMedium?.copyWith(color: onSurface),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
