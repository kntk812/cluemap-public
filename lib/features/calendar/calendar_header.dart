import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/account/component/profile_header/profile_header_avatar.dart';
import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/main_navigation.dart';
import 'package:cluemap/shared/l10n/app_localizations_context.dart';
import 'package:cluemap/shared/page_router.dart';

class CalendarHeader extends ConsumerWidget implements PreferredSizeWidget {
  const CalendarHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentUserId = ref.watch(profileProvider).valueOrNull?.id ??
        Supabase.instance.client.auth.currentUser?.id;
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();

    return AppBar(
      centerTitle: false,
      leading: IconButton(
        icon: Icon(
          Symbols.menu_rounded,
          color: colorScheme.onSurface,
        ),
        onPressed: () {
          MainNavigation.scaffoldKey.currentState?.openDrawer();
        },
      ),
      titleSpacing: 0,
      title: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.calendar_coming_soon)),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateFormat.yMMMM(locale).format(now),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                  fontSize: 20.0,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Symbols.arrow_drop_down_rounded,
                color: colorScheme.onSurface,
              ),
            ],
          ),
        ),
      ),
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      actionsPadding: const EdgeInsets.only(right: 12.0),
      actions: [
        IconButton(
          icon: Icon(Symbols.search_rounded, color: colorScheme.onSurface),
          tooltip: l10n.calendar_header_search,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.calendar_coming_soon)),
            );
          },
        ),
        IconButton(
          icon: Icon(Symbols.add_rounded, color: colorScheme.onSurface),
          tooltip: l10n.calendar_header_add,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.calendar_coming_soon)),
            );
          },
        ),
        if (currentUserId != null)
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: InkWell(
              onTap: () => context.push(AppRoutes.profileLocation(currentUserId)),
              borderRadius: BorderRadius.circular(16),
              child: const ProfileHeaderAvatar(diameter: 32),
            ),
          ),
      ],
    );
  }
}
