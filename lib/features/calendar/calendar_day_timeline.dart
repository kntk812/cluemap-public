import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/calendar/calendar_day_groups.dart';
import 'package:cluemap/features/calendar/calendar_day_section_header.dart';
import 'package:cluemap/features/calendar/calendar_posts_provider.dart';
import 'package:cluemap/features/calendar/calendar_timeline_placeholder_row.dart';
import 'package:cluemap/shared/l10n/app_localizations_context.dart';

class CalendarDayTimeline extends ConsumerWidget {
  const CalendarDayTimeline({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final postsAsync = ref.watch(calendarUserPostsProvider(userId));

    return postsAsync.when(
      data: (posts) {
        if (posts.isEmpty) {
          return Center(
            child: Text(
              l10n.calendar_posts_empty_hint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        final groups = calendarDayGroupsFromPosts(posts);

        return CustomScrollView(
          slivers: [
            for (final group in groups) ...[
              SliverToBoxAdapter(
                child: CalendarDaySectionHeader(localDay: group.localDay),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const CalendarTimelinePlaceholderRow(),
                  childCount: group.posts.length,
                ),
              ),
            ],
          ],
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(color: colorScheme.primary),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.calendar_posts_loadError,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
