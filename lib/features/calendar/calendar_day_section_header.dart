import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cluemap/shared/l10n/app_localizations_context.dart';

class CalendarDaySectionHeader extends StatelessWidget {
  const CalendarDaySectionHeader({super.key, required this.localDay});

  final DateTime localDay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final localeName = Localizations.localeOf(context).toString();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final normalizedLocalDay = DateTime(localDay.year, localDay.month, localDay.day);

    String label;
    if (normalizedLocalDay == today) {
      label = l10n.calendar_day_today;
    } else if (normalizedLocalDay == tomorrow) {
      label = l10n.calendar_day_tomorrow;
    } else {
      label = DateFormat('EEEE, MMM d', localeName).format(localDay);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
