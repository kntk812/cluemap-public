import 'package:flutter/material.dart';
import 'package:cluemap/shared/l10n/app_localizations_context.dart';

Future<bool?> showDeleteFolderConfirmDialog(
  BuildContext context,
  String folderName,
) async {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;
      final titleStyle = theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: -0.2,
      );
      return AlertDialog(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        title: Text(
          l10n.chat_folder_delete_confirm(folderName),
          style: titleStyle,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        actionsAlignment: MainAxisAlignment.end,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              MaterialLocalizations.of(context).cancelButtonLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.chat_folder_delete_submit),
          ),
        ],
      );
    },
  );
}
