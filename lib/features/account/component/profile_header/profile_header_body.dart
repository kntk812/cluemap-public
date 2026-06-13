import 'package:cluemap/features/account/user/public_user_summary_provider.dart';
import 'package:cluemap/features/account/component/profile_header/profile_header_avatar.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Name, handle, and avatar row for [ProfileHeader] (text leading, avatar end).
class ProfileHeaderBody extends StatelessWidget {
  const ProfileHeaderBody({
    super.key,
    required this.summary,
    required this.avatarBusy,
    this.onAvatarTap,
  });

  final PublicUserSummary? summary;
  final bool avatarBusy;
  final Future<void> Function()? onAvatarTap;

  /// Figma-based sizes (logical px).
  static const double _nameFontSize = 20.5;
  static const double _handleFontSize = 12.5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final name = summary?.name?.trim();
    final handle = summary?.handle ?? '';
    final hasName = name != null && name.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasName)
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: _nameFontSize,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.onSurface,
                  ),
                ),
              if (handle.isNotEmpty) ...[
                if (hasName) const SizedBox(height: 4),
                Text(
                  '@$handle',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: _handleFontSize,
                    fontWeight: FontWeight.w400,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 16),
        ProfileHeaderAvatar(
          iconPath: summary?.icon,
          busy: avatarBusy,
          onTap: onAvatarTap,
          semanticsLabel: onAvatarTap != null
              ? l10n.auth_createUser_photoSelect
              : null,
        ),
      ],
    );
  }
}
