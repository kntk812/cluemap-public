import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:cluemap/features/dm/chat_conversation_title.dart';
import 'package:cluemap/features/dm/chat_conversations_repository.dart';
import 'package:cluemap/shared/image/supabase_signed_url_repository.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// One row in [ChatListPage]: DM peer avatar or group icon, title, preview, time.
class WidgetChatListItem extends StatelessWidget {
  const WidgetChatListItem({
    super.key,
    required this.l10n,
    required this.row,
    required this.onTap,
    this.timeLabel,
  });

  final AppLocalizations l10n;
  final ChatConversationRow row;
  final VoidCallback onTap;
  final String? timeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final title = chatConversationTitle(l10n, row);
    final preview = row.lastMessagePreview?.trim();

    return ListTile(
      leading: _ConversationLeading(row: row),
      title: Text(
        title,
        style: theme.textTheme.titleSmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: preview != null && preview.isNotEmpty
          ? Text(
              preview,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: row.unreadCount > 0 || timeLabel != null
          ? _ChatListItemTrailing(
              theme: theme,
              colorScheme: colorScheme,
              unreadCount: row.unreadCount,
              timeLabel: timeLabel,
            )
          : null,
      onTap: onTap,
    );
  }
}

class _ChatListItemTrailing extends StatelessWidget {
  const _ChatListItemTrailing({
    required this.theme,
    required this.colorScheme,
    required this.unreadCount,
    required this.timeLabel,
  });

  final ThemeData theme;
  final ColorScheme colorScheme;
  final int unreadCount;
  final String? timeLabel;

  @override
  Widget build(BuildContext context) {
    final hasUnread = unreadCount > 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasUnread) ...[
          Badge(
            label: Text(
              unreadCount > 99 ? '99+' : '$unreadCount',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onError,
              ),
            ),
            backgroundColor: colorScheme.error,
          ),
          if (timeLabel != null) const SizedBox(width: 8),
        ],
        if (timeLabel != null)
          Text(
            timeLabel!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _ConversationLeading extends StatelessWidget {
  const _ConversationLeading({required this.row});

  final ChatConversationRow row;

  static const double _radius = 24;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final kind = row.kind;

    if (kind == 'group') {
      return CircleAvatar(
        radius: _radius,
        backgroundColor: colorScheme.secondaryContainer,
        child: Icon(
          Symbols.group_rounded,
          fill: 1,
          color: colorScheme.onSecondaryContainer,
        ),
      );
    }

    final peer = row.peerProfile;
    final iconPath = peer?['icon']?.toString().trim();
    if (iconPath == null || iconPath.isEmpty) {
      return CircleAvatar(
        radius: _radius,
        backgroundColor: colorScheme.surfaceContainerHighest,
        child: Icon(
          Symbols.person_rounded,
          fill: 1,
          color: colorScheme.onSurfaceVariant,
        ),
      );
    }

    return FutureBuilder<String>(
      future: SupabaseSignedUrlRepository.signedUrl(
        bucket: 'post_images',
        objectPath: iconPath,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return CircleAvatar(
            radius: _radius,
            backgroundImage: NetworkImage(snapshot.data!),
          );
        }
        if (snapshot.hasError) {
          return CircleAvatar(
            radius: _radius,
            backgroundColor: colorScheme.surfaceContainerHighest,
            child: Icon(
              Symbols.person_rounded,
              fill: 1,
              color: colorScheme.onSurfaceVariant,
            ),
          );
        }
        return CircleAvatar(
          radius: _radius,
          backgroundColor: colorScheme.surfaceContainerHighest,
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    );
  }
}
