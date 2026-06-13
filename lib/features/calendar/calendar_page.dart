import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/calendar/calendar_day_timeline.dart';
import 'package:cluemap/features/calendar/calendar_header.dart';

/// Calendar tab: photo posts for the signed-in user, grouped by date.
class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final userId = ref.watch(profileProvider).valueOrNull?.id ??
        Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      appBar: const CalendarHeader(),
      body: userId != null && userId.isNotEmpty
          ? CalendarDayTimeline(userId: userId)
          : Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
    );
  }
}
