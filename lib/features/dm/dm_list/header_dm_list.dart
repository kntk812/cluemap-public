import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/dm/chat_folders_repository.dart';
import 'package:cluemap/features/dm/chat_list_provider.dart';
import 'package:cluemap/features/dm/dm_list/dialog_create_folder.dart';
import 'package:cluemap/features/dm/dm_list/widget_create_action_menu_item.dart';
import 'package:cluemap/shared/l10n/app_localizations_context.dart';
import 'package:cluemap/shared/page_router.dart';

enum DmCreateAction {
  dm,
  group,
  folder,
}

class HeaderDmList extends ConsumerWidget implements PreferredSizeWidget {
  const HeaderDmList({
    super.key,
    required this.isFolderDetail,
    required this.folderName,
    required this.handleTitle,
    this.onBackPressed,
  });

  final bool isFolderDetail;
  final String? folderName;
  final String handleTitle;
  final VoidCallback? onBackPressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentUserId = ref.watch(profileProvider).valueOrNull?.id ??
        Supabase.instance.client.auth.currentUser?.id;
    final canOpenProfileFromTitle = !isFolderDetail && currentUserId != null;

    return AppBar(
      centerTitle: false,
      leading: isFolderDetail
          ? IconButton(
              icon: Icon(
                Symbols.arrow_back_rounded,
                color: colorScheme.onSurface,
              ),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBackPressed,
            )
          : null,
      titleSpacing: 16,
      title: InkWell(
        onTap: canOpenProfileFromTitle
            ? () => context.push(AppRoutes.profileLocation(currentUserId))
            : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            isFolderDetail
                ? (folderName ?? l10n.chat_folder_create_title)
                : handleTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
              fontSize: 20.0,
            ),
          ),
        ),
      ),
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      actionsPadding: const EdgeInsets.only(right: 12.0),
      actions: [
        PopupMenuButton<DmCreateAction>(
          tooltip: l10n.chat_app_bar_add_participants,
          popUpAnimationStyle: AnimationStyle.noAnimation,
          position: PopupMenuPosition.under,
          offset: const Offset(0, 8),
          color: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          menuPadding: const EdgeInsets.symmetric(vertical: 6),
          onSelected: (value) => _onCreateMenuSelected(context, ref, value),
          itemBuilder: (context) => [
            PopupMenuItem<DmCreateAction>(
              value: DmCreateAction.dm,
              child: CreateActionMenuItem(
                icon: Symbols.person_add_rounded,
                label: l10n.chat_add_menu_create_dm,
              ),
            ),
            PopupMenuItem<DmCreateAction>(
              value: DmCreateAction.group,
              child: CreateActionMenuItem(
                icon: Symbols.group_add_rounded,
                label: l10n.chat_add_menu_create_group,
              ),
            ),
            PopupMenuItem<DmCreateAction>(
              value: DmCreateAction.folder,
              child: CreateActionMenuItem(
                icon: Symbols.create_new_folder_rounded,
                label: l10n.chat_add_menu_create_folder,
              ),
            ),
          ],
          icon: const Icon(
            Symbols.add_rounded,
          ),
        ),
      ],
    );
  }

  Future<void> _onCreateMenuSelected(
    BuildContext context,
    WidgetRef ref,
    DmCreateAction action,
  ) async {
    final l10n = context.l10n;
    switch (action) {
      case DmCreateAction.dm:
        context.push(AppRoutes.dmNewUsersLocation(kind: 'dm'));
        return;
      case DmCreateAction.group:
        context.push(AppRoutes.dmNewUsersLocation(kind: 'group'));
        return;
      case DmCreateAction.folder:
        final name = await showCreateFolderDialog(context);
        if (name == null) return;
        if (!context.mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        try {
          await ChatFoldersRepository(
            Supabase.instance.client,
          ).createFolder(name);
          ref.invalidate(chatExplorerSectionsProvider);
        } catch (e) {
          if (context.mounted) {
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.chat_folder_create_error)),
            );
          }
        }
        return;
    }
  }
}
