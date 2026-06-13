import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class RouteHeader extends StatelessWidget {
  final RouteMode mode;
  final VoidCallback onPop;

  const RouteHeader({
    super.key,
    required this.mode,
    required this.onPop,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final titles = {
      RouteMode.car: l10n.route_car,
      RouteMode.walk: l10n.route_walk,
      RouteMode.bike: l10n.route_bike,
      RouteMode.transit: l10n.route_transit,
    };
    final onSurface = colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onPop,
            icon: Icon(Symbols.arrow_back_rounded, color: onSurface),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          ),
          Expanded(
            child: Text(
              titles[mode] ?? '',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
