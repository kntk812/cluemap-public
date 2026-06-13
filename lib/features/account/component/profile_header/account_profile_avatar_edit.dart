import 'package:cluemap/features/account/user/public_user_summary_provider.dart';
import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/account/component/profile_header/pick_circle_avatar.dart';
import 'package:cluemap/shared/image/upload_user_avatar.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Camera / gallery / remove sheet, upload, and `users.icon` update for the
/// signed-in user. Used from [AccountProfilePage] (same flow as the former
/// onboarding photo step, now only on the profile screen).
Future<void> runAccountProfileAvatarEditFlow({
  required BuildContext context,
  required WidgetRef ref,
  required String userId,
  required void Function(bool busy) setAvatarBusy,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final iconAsync = ref.read(publicUserSummaryProvider(userId));
  final hasIcon = (iconAsync.valueOrNull?.icon ?? '').trim().isNotEmpty;

  final choice = await showProfileAvatarEditSheet(
    context,
    l10n,
    showRemoveOption: hasIcon,
  );
  if (!context.mounted || choice == null) return;

  if (choice == AvatarProfileEditChoice.remove) {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.account_profile_avatarRemove),
          content: Text(l10n.account_profile_avatarRemoveDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.account_cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.account_confirmDelete),
            ),
          ],
        );
      },
    );
    if (confirm != true || !context.mounted) return;
    setAvatarBusy(true);
    try {
      await _persistAccountProfileIcon(
        context: context,
        ref: ref,
        userId: userId,
        storagePath: null,
      );
    } finally {
      if (context.mounted) setAvatarBusy(false);
    }
    return;
  }

  final useCamera = choice == AvatarProfileEditChoice.camera;
  setAvatarBusy(true);
  try {
    final path = await pickAndCropCircleAvatar(
      context,
      l10n,
      skipSheetUseCamera: useCamera,
    );
    if (!context.mounted || path == null) return;
    final storagePath = await uploadUserAvatarIfPossible(path);
    if (!context.mounted) return;
    if (storagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.account_profile_avatarUpdateFailed)),
      );
      return;
    }
    await _persistAccountProfileIcon(
      context: context,
      ref: ref,
      userId: userId,
      storagePath: storagePath,
    );
  } finally {
    if (context.mounted) setAvatarBusy(false);
  }
}

Future<void> _persistAccountProfileIcon({
  required BuildContext context,
  required WidgetRef ref,
  required String userId,
  required String? storagePath,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final uid = Supabase.instance.client.auth.currentUser?.id;
  if (uid == null) return;
  try {
    await Supabase.instance.client
        .from('users')
        .update({'icon': storagePath})
        .eq('id', uid);
    ref.invalidate(publicUserSummaryProvider(userId));
    ref.invalidate(profileProvider);
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.account_profile_avatarUpdateFailed)),
    );
  }
}
