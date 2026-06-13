import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:cluemap/features/dm/chat_bubble_layout.dart';
import 'package:cluemap/features/dm/chat_messages_repository.dart';
import 'package:cluemap/features/dm/dm_list/dm_list_utils.dart';
import 'package:cluemap/shared/image/supabase_signed_url_repository.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/theme/dm_chat_bubble_theme.dart';

/// DM / thread message bubble. Long-press to quote.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    required this.onQuote,
    required this.groupPosition,
    required this.gapAbove,
    this.peerIconPath,
    this.showPeerAvatar = false,
    this.onOpenThread,
    this.isRoot = false,
  });

  final ChatMessageRow message;
  final bool isMine;
  final VoidCallback onQuote;
  final ChatBubbleGroupPosition groupPosition;
  final double gapAbove;
  final String? peerIconPath;
  final bool showPeerAvatar;
  final VoidCallback? onOpenThread;
  final bool isRoot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bubbleTheme = context.dmChatBubble;
    final l10n = AppLocalizations.of(context)!;
    final text = message.textBody;
    final body = text.isNotEmpty ? text : message.content.toString();
    final quoteText = message.quotePreview?.textBody ?? '';
    final textColor = colorScheme.onSurface;
    final hasQuote = message.quoteMessageId != null;

    final bodyRadius = ChatBubbleLayout.borderRadius(
      isMine: isMine,
      position: groupPosition,
    );
    final localeName = Localizations.localeOf(context).toString();
    final timeLabel = formatChatBubbleTime(localeName, message.createdAt);
    final metaStyle = theme.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      height: 1.2,
    );
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.82;

    final bubbleColumn = Column(
      crossAxisAlignment:
          isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasQuote) ...[
          _QuoteBlock(
            isMine: isMine,
            bubbleTheme: bubbleTheme,
            text: quoteText.isEmpty ? l10n.chat_quote_deleted : quoteText,
            textStyle: theme.textTheme.bodySmall?.copyWith(
              color: bubbleTheme.quoteTextColor,
            ),
          ),
          const SizedBox(height: ChatBubbleLayout.gapQuoteToBody),
        ],
        _BubbleShell(
          isMine: isMine,
          bubbleTheme: bubbleTheme,
          borderRadius: bodyRadius,
          border: isRoot ? Border.all(color: colorScheme.primary) : null,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: textColor,
                ),
              ),
              if (message.replyCount > 0 && onOpenThread != null) ...[
                const SizedBox(height: 6),
                TextButton(
                  onPressed: onOpenThread,
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.chat_thread_reply_count(message.replyCount),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final metaColumn = _ChatMessageMeta(
      isMine: isMine,
      timeLabel: timeLabel,
      showRead: isMine && message.readCount > 0,
      readLabel: l10n.chat_read,
      style: metaStyle,
    );
    final peerAvatar = _PeerAvatar(
      isVisible: !isMine && showPeerAvatar,
      iconPath: peerIconPath,
    );

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(top: gapAbove),
        child: GestureDetector(
          onLongPress: onQuote,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxBubbleWidth),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: isMine
                  ? [
                      metaColumn,
                      const SizedBox(width: ChatBubbleLayout.gapMetaToBubble),
                      bubbleColumn,
                    ]
                  : [
                      peerAvatar,
                      const SizedBox(width: 8),
                      bubbleColumn,
                      const SizedBox(width: ChatBubbleLayout.gapMetaToBubble),
                      metaColumn,
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatMessageMeta extends StatelessWidget {
  const _ChatMessageMeta({
    required this.isMine,
    required this.timeLabel,
    required this.showRead,
    required this.readLabel,
    required this.style,
  });

  final bool isMine;
  final String timeLabel;
  final bool showRead;
  final String readLabel;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (showRead) Text(readLabel, style: style),
        if (showRead) const SizedBox(height: 2),
        Text(timeLabel, style: style),
      ],
    );
  }
}

/// Quote preview above the body bubble: divider line + tinted quote shell.
class _QuoteBlock extends StatelessWidget {
  const _QuoteBlock({
    required this.isMine,
    required this.bubbleTheme,
    required this.text,
    required this.textStyle,
  });

  final bool isMine;
  final DmChatBubbleTheme bubbleTheme;
  final String text;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final quoteBubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bubbleTheme.quoteBackground,
        borderRadius: ChatBubbleLayout.quoteBorderRadius(isMine: isMine),
      ),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: textStyle,
      ),
    );

    final divider = Container(
      width: bubbleTheme.quoteDividerWidth,
      color: bubbleTheme.quoteDividerColor,
    );

    return IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: isMine
            ? [
                quoteBubble,
                const SizedBox(width: ChatBubbleLayout.gapQuoteDividerToBubble),
                divider,
              ]
            : [
                divider,
                const SizedBox(width: ChatBubbleLayout.gapQuoteDividerToBubble),
                quoteBubble,
              ],
      ),
    );
  }
}

class _PeerAvatar extends StatelessWidget {
  const _PeerAvatar({
    required this.isVisible,
    required this.iconPath,
  });

  final bool isVisible;
  final String? iconPath;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (!isVisible) {
      return const SizedBox(width: 24, height: 24);
    }
    final path = iconPath?.trim();
    if (path == null || path.isEmpty) {
      return _PeerAvatarFallback(colorScheme: colorScheme);
    }
    return FutureBuilder<String>(
      future: SupabaseSignedUrlRepository.signedUrl(
        bucket: 'post_images',
        objectPath: path,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return SizedBox(
            width: 24,
            height: 24,
            child: CircleAvatar(
              radius: 12,
              backgroundImage: NetworkImage(snapshot.data!),
            ),
          );
        }
        return _PeerAvatarFallback(colorScheme: colorScheme);
      },
    );
  }
}

class _PeerAvatarFallback extends StatelessWidget {
  const _PeerAvatarFallback({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: CircleAvatar(
        radius: 12,
        backgroundColor: colorScheme.surfaceContainerHighest,
        child: Icon(
          Symbols.person_rounded,
          size: 16,
          fill: 1,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _BubbleShell extends StatelessWidget {
  const _BubbleShell({
    required this.isMine,
    required this.bubbleTheme,
    required this.borderRadius,
    required this.border,
    required this.padding,
    required this.child,
  });

  final bool isMine;
  final DmChatBubbleTheme bubbleTheme;
  final BorderRadius borderRadius;
  final BoxBorder? border;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: isMine ? null : bubbleTheme.peerBackground,
      gradient: isMine ? bubbleTheme.mineGradient : null,
      borderRadius: borderRadius,
      border: border,
    );

    return Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );
  }
}
