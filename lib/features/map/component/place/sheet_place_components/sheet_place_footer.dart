import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/theme/light_theme.dart';

class PlaceSheetFooter extends StatelessWidget {
  const PlaceSheetFooter({
    super.key,
    required this.l10n,
    required this.onPostPressed,
    required this.onRoutePressed,
  });

  final AppLocalizations l10n;
  final Future<void> Function() onPostPressed;

  /// When null, the route button is disabled.
  final VoidCallback? onRoutePressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 10.0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
                child: ElevatedButton.icon(
                  onPressed: onRoutePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  icon: const Icon(
                    Symbols.turn_right_rounded,
                    weight: 700,
                    size: 24,
                    grade: 200,
                  ),
                  label: Text(
                    l10n.location_route,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: () async => onPostPressed(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: gray,
                  side: const BorderSide(color: gray),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                icon: const Icon(Symbols.add_rounded, size: 22),
                label: Text(
                  l10n.location_post,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: OutlinedButton.icon(
                  onPressed: () {/* TODO: 周辺検索 */},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gray,
                    side: const BorderSide(color: gray),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  icon: const Icon(Symbols.search_rounded, size: 22),
                  label: Text(
                    l10n.location_search,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
