import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/dm/chat_bubble_layout.dart';
import 'package:cluemap/features/dm/chat_messages_provider.dart';
import 'package:cluemap/features/dm/chat_messages_repository.dart';
import 'package:cluemap/features/dm/widget_chat_date_separator.dart';
import 'package:cluemap/features/dm/widget_chat_message_bubble.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

final chatThreadRootMessageProvider =
    FutureProvider.autoDispose.family<ChatMessageRow?, String>((ref, messageId) {
  return ChatMessagesRepository(Supabase.instance.client).fetchMessageById(messageId);
});

class PageChatThread extends ConsumerWidget {
  const PageChatThread({
    super.key,
    required this.conversationId,
    required this.rootMessageId,
  });

  final String conversationId;
  final String rootMessageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final rootAsync = ref.watch(chatThreadRootMessageProvider(rootMessageId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chat_thread_title)),
      body: rootAsync.when(
        data: (root) {
          if (root == null) {
            return Center(child: Text(l10n.chat_thread_root_not_found));
          }
          final key = ChatMessagesKey(
            conversationId: conversationId,
            channelId: root.channelId,
            parentMessageId: rootMessageId,
          );
          return _ThreadBody(rootMessage: root, msgKey: key);
        },
        loading: () => Center(
          child: CircularProgressIndicator(color: theme.colorScheme.primary),
        ),
        error: (_, __) => Center(child: Text(l10n.chat_messages_load_error)),
      ),
    );
  }
}

class _ThreadBody extends ConsumerStatefulWidget {
  const _ThreadBody({
    required this.rootMessage,
    required this.msgKey,
  });

  final ChatMessageRow rootMessage;
  final ChatMessagesKey msgKey;

  @override
  ConsumerState<_ThreadBody> createState() => _ThreadBodyState();
}

class _ThreadBodyState extends ConsumerState<_ThreadBody> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  bool _sending = false;
  ChatMessageRow? _quoteTarget;

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _textController.text;
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref.read(chatMessagesProvider(widget.msgKey).notifier).sendText(
            text,
            quoteMessageId: _quoteTarget?.id,
          );
      if (mounted) _textController.clear();
      if (mounted) setState(() => _quoteTarget = null);
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.chat_send_failed)));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final uid = Supabase.instance.client.auth.currentUser?.id;
    final repliesAsync = ref.watch(chatMessagesProvider(widget.msgKey));

    return Column(
      children: [
        Expanded(
          child: repliesAsync.when(
            data: (replies) {
              final rows = <ChatMessageRow>[widget.rootMessage, ...replies];
              final timeline = ChatBubbleLayout.buildTimeline(rows);
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: timeline.length,
                itemBuilder: (context, index) {
                  final item = timeline[index];
                  return switch (item) {
                    ChatDateSeparatorItem(:final day) =>
                      ChatDateSeparator(day: day),
                    ChatMessageTimelineItem(
                      message: final message,
                      position: final position,
                      gapAbove: final gapAbove,
                    ) =>
                      ChatMessageBubble(
                        message: message,
                        isMine: uid != null && message.senderId == uid,
                        isRoot: message.id == widget.rootMessage.id,
                        groupPosition: position,
                        gapAbove: gapAbove,
                        peerIconPath: message.senderIconPath,
                        showPeerAvatar: position ==
                                ChatBubbleGroupPosition.single ||
                            position == ChatBubbleGroupPosition.last,
                        onQuote: () => setState(() => _quoteTarget = message),
                      ),
                  };
                },
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
            error: (_, __) => Center(child: Text(l10n.chat_messages_load_error)),
          ),
        ),
        Divider(height: 1, color: colorScheme.outlineVariant),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_quoteTarget != null) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l10n.chat_quote_replying_to}: ${_quoteTarget!.textBody}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _quoteTarget = null),
                          icon: const Icon(Symbols.close_rounded),
                          tooltip:
                              MaterialLocalizations.of(context).closeButtonTooltip,
                        ),
                      ],
                    ),
                  ),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        focusNode: _focusNode,
                        minLines: 1,
                        maxLines: 5,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: l10n.chat_message_hint,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filled(
                      onPressed: _sending ? null : _send,
                      icon: _sending
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Symbols.send_rounded),
                      tooltip: l10n.chat_send,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
