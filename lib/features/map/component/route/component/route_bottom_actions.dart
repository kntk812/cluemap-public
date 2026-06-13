import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class RouteBottomActions extends StatelessWidget {
  final bool loading;
  final RouteResult? currentResult;
  final RouteMode mode;
  final VoidCallback? onStartNavigation;

  const RouteBottomActions({
    super.key,
    required this.loading,
    required this.currentResult,
    required this.mode,
    this.onStartNavigation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final canNavi = currentResult != null && !loading && mode != RouteMode.transit;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: ElevatedButton.icon(
              onPressed: canNavi ? onStartNavigation : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              icon: const Icon(Symbols.navigation_rounded),
              label: Text(
                l10n.route_startNavi,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
