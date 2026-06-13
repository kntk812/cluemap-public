import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/dm/chat_folders_repository.dart';
import 'package:cluemap/features/dm/chat_list_provider.dart';
import 'package:cluemap/features/dm/dm_list/dialog_delete_folder.dart';
import 'package:cluemap/shared/l10n/app_localizations_context.dart';

enum DmFolderMenuAction { delete }

Future<void> onFolderMenuSelected(
  BuildContext context,
  WidgetRef ref,
  ChatFolderRow folder,
  DmFolderMenuAction action,
) async {
  switch (action) {
    case DmFolderMenuAction.delete:
      final confirmed = await showDeleteFolderConfirmDialog(context, folder.name);
      if (confirmed != true) return;
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ChatFoldersRepository(
          Supabase.instance.client,
        ).deleteFolder(folder.id);
        ref.invalidate(chatExplorerSectionsProvider);
      } catch (e) {
        if (context.mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text(context.l10n.chat_folder_delete_error)),
          );
        }
      }
      return;
  }
}
