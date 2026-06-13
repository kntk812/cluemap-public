import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/dm/chat_channels_repository.dart';
import 'package:cluemap/features/dm/chat_conversation_title.dart';
import 'package:cluemap/features/dm/chat_list_provider.dart';
import 'package:cluemap/features/dm/chat_bubble_layout.dart';
import 'package:cluemap/features/dm/chat_messages_provider.dart';
import 'package:cluemap/features/dm/chat_messages_repository.dart';
import 'package:cluemap/features/dm/widget_chat_date_separator.dart';
import 'package:cluemap/features/dm/widget_chat_message_bubble.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/page_router.dart';

/// Single conversation (04 A-2): messages, send, Realtime. [conversationId] is `chat_conversations.id`.
class PageChat extends ConsumerStatefulWidget {
  const PageChat({
    super.key,
    required this.conversationId,
  });

  final String conversationId;

  @override
  ConsumerState<PageChat> createState() => _PageChatState();
}

class _PageChatState extends ConsumerState<PageChat> {
  void _showMessageFilterBottomSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: _PageChatMessageFilterSheet(
            conversationId: widget.conversationId,
            l10n: l10n,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final headerAsync =
        ref.watch(chatConversationPageHeaderProvider(widget.conversationId));
    final cachedConversation = ref
        .watch(chatConversationsListProvider)
        .valueOrNull
        ?.where((e) => e.id == widget.conversationId)
        .firstOrNull;

    final resolvedConversation = headerAsync.valueOrNull ?? cachedConversation;
    final resolvedKind = resolvedConversation?.kind;
    final peerProfile = resolvedConversation?.peerProfile;
    final dmPeerUserId = resolvedKind == 'dm'
        ? (peerProfile == null ? null : peerProfile['id']?.toString())
        : null;
    // Never leave + disabled: null kind makes IconButton nearly invisible (M3).
    final kindForNewChat = resolvedKind ?? 'dm';

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: headerAsync.when(
          data: (row) => _ChatAppBarTitle(
            title: row == null
                ? l10n.chat_conversation_title
                : chatConversationTitle(l10n, row),
            onTap: dmPeerUserId == null
                ? null
                : () => context.push(AppRoutes.profileLocation(dmPeerUserId)),
          ),
          loading: () => _ChatAppBarTitle(
            title: cachedConversation == null
                ? l10n.chat_conversation_title
                : chatConversationTitle(l10n, cachedConversation),
            onTap: dmPeerUserId == null
                ? null
                : () => context.push(AppRoutes.profileLocation(dmPeerUserId)),
          ),
          error: (_, __) => _ChatAppBarTitle(
            title: cachedConversation == null
                ? l10n.chat_conversation_title
                : chatConversationTitle(l10n, cachedConversation),
            onTap: dmPeerUserId == null
                ? null
                : () => context.push(AppRoutes.profileLocation(dmPeerUserId)),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Symbols.search_rounded),
            tooltip: l10n.chat_app_bar_search_messages,
            onPressed: () => _showMessageFilterBottomSheet(context),
          ),
          if (resolvedKind != 'dm')
            IconButton(
              icon: const Icon(Symbols.add_rounded),
              tooltip: l10n.chat_app_bar_add_participants,
              onPressed: () => context.push(
                AppRoutes.dmNewUsersLocation(kind: kindForNewChat),
              ),
            ),
        ],
      ),
      body: headerAsync.when(
        data: (row) {
          final resolved = row ?? cachedConversation;
          if (resolved == null) {
            return Center(child: Text(l10n.chat_messages_load_error));
          }
          if (resolved.kind == 'group') {
            return _GroupChatBody(conversationId: widget.conversationId);
          }
          return _MarkConversationReadListener(
            scope: ChatMessagesKey(
              conversationId: widget.conversationId,
              channelId: null,
            ),
            child: _ChatMessagesPanel(
              msgKey: ChatMessagesKey(
                conversationId: widget.conversationId,
                channelId: null,
              ),
            ),
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(color: theme.colorScheme.primary),
        ),
        error: (_, __) {
          if (cachedConversation != null) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text(
                    l10n.chat_sync_failed_showing_cached,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: cachedConversation.kind == 'group'
                      ? _GroupChatBody(conversationId: widget.conversationId)
                      : _MarkConversationReadListener(
                          scope: ChatMessagesKey(
                            conversationId: widget.conversationId,
                            channelId: null,
                          ),
                          child: _ChatMessagesPanel(
                            msgKey: ChatMessagesKey(
                              conversationId: widget.conversationId,
                              channelId: null,
                            ),
                          ),
                        ),
                ),
              ],
            );
          }
          return Center(child: Text(l10n.chat_messages_load_error));
        },
      ),
    );
  }
}

ChatChannelRow? _defaultChannel(List<ChatChannelRow> channels) {
  final defaults = channels.where((c) => c.isDefault).toList();
  if (defaults.isNotEmpty) return defaults.first;
  if (channels.isEmpty) return null;
  final sorted = [...channels]
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return sorted.first;
}

class _GroupChatBody extends ConsumerWidget {
  const _GroupChatBody({required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final channelsAsync = ref.watch(chatChannelsProvider(conversationId));

    return channelsAsync.when(
      data: (channels) {
        final defaultCh = _defaultChannel(channels);
        if (defaultCh == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.chat_group_no_channels,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final extras = channels.where((c) => !c.isDefault).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        final tabCount = 2 + extras.length;

        return DefaultTabController(
          key: ValueKey('$conversationId|$tabCount'),
          length: tabCount,
          child: Column(
            children: [
              TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: l10n.chat_tab_talk),
                  Tab(text: l10n.chat_tab_posts),
                  ...extras.map(
                    (c) => Tab(text: '#${c.name}'),
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _MarkConversationReadListener(
                      scope: ChatMessagesKey(
                        conversationId: conversationId,
                        channelId: defaultCh.id,
                      ),
                      child: _ChatMessagesPanel(
                        msgKey: ChatMessagesKey(
                          conversationId: conversationId,
                          channelId: defaultCh.id,
                        ),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.chat_posts_placeholder,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    ...extras.map(
                      (c) => _ChatMessagesPanel(
                        msgKey: ChatMessagesKey(
                          conversationId: conversationId,
                          channelId: c.id,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(color: colorScheme.primary),
      ),
      error: (_, __) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.chat_channels_load_error,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () =>
                    ref.invalidate(chatChannelsProvider(conversationId)),
                child: Text(l10n.chat_list_retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatAppBarTitle extends StatelessWidget {
  const _ChatAppBarTitle({
    required this.title,
    this.onTap,
  });

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return Text(title);
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Text(title),
      ),
    );
  }
}

class _MarkConversationReadListener extends ConsumerStatefulWidget {
  const _MarkConversationReadListener({
    required this.scope,
    required this.child,
  });

  final ChatMessagesKey scope;
  final Widget child;

  @override
  ConsumerState<_MarkConversationReadListener> createState() =>
      _MarkConversationReadListenerState();
}

class _MarkConversationReadListenerState
    extends ConsumerState<_MarkConversationReadListener> {
  bool _didMarkRead = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(
      chatMessagesProvider(widget.scope),
      (previous, next) {
        if (!next.hasValue || _didMarkRead) return;
        _didMarkRead = true;
        final conversationId = widget.scope.conversationId;
        unawaited(
          ChatMessagesRepository(Supabase.instance.client)
              .markConversationRead(conversationId)
              .then(
                (_) => ChatMessagesRepository(Supabase.instance.client)
                    .markMessagesRead(conversationId),
              )
              .then((_) {
                if (!mounted) return;
                ref.invalidate(chatConversationsListProvider);
              })
              .catchError((Object _) {
                if (mounted) {
                  setState(() => _didMarkRead = false);
                }
              }),
        );
      },
    );
    return widget.child;
  }
}

class _ChatMessagesPanel extends ConsumerStatefulWidget {
  const _ChatMessagesPanel({
    required this.msgKey,
  });

  final ChatMessagesKey msgKey;

  @override
  ConsumerState<_ChatMessagesPanel> createState() => _ChatMessagesPanelState();
}

class _ChatMessagesPanelState extends ConsumerState<_ChatMessagesPanel> {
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
      if (mounted) {
        _textController.clear();
        setState(() => _quoteTarget = null);
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.chat_send_failed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final uid = Supabase.instance.client.auth.currentUser?.id;

    final messagesAsync = ref.watch(chatMessagesProvider(widget.msgKey));
    final filterQuery = ref
        .watch(pageChatMessageFilterProvider(widget.msgKey.conversationId))
        .trim()
        .toLowerCase();

    return Column(
      children: [
        Expanded(
          child: messagesAsync.when(
            data: (messages) {
              if (messages.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.chat_messages_empty,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final filtered = filterQuery.isEmpty
                  ? messages
                  : messages.where((m) {
                      final body = m.textBody.toLowerCase();
                      final raw = m.content.toString().toLowerCase();
                      return body.contains(filterQuery) ||
                          raw.contains(filterQuery);
                    }).toList();
              if (filtered.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.chat_messages_no_search_results,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final timeline = ChatBubbleLayout.buildTimeline(filtered);
              return ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                        groupPosition: position,
                        gapAbove: gapAbove,
                        peerIconPath: message.senderIconPath,
                        showPeerAvatar: position ==
                                ChatBubbleGroupPosition.single ||
                            position == ChatBubbleGroupPosition.last,
                        onQuote: () => setState(() => _quoteTarget = message),
                        onOpenThread: message.replyCount > 0
                            ? () {
                                context.push(
                                  AppRoutes.dmChatThreadLocation(
                                    widget.msgKey.conversationId,
                                    message.id,
                                  ),
                                );
                              }
                            : null,
                      ),
                  };
                },
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
            error: (_, __) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.chat_messages_load_error,
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(chatMessagesProvider(widget.msgKey)),
                      child: Text(l10n.chat_list_retry),
                    ),
                  ],
                ),
              ),
            ),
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

class _PageChatMessageFilterSheet extends ConsumerStatefulWidget {
  const _PageChatMessageFilterSheet({
    required this.conversationId,
    required this.l10n,
  });

  final String conversationId;
  final AppLocalizations l10n;

  @override
  ConsumerState<_PageChatMessageFilterSheet> createState() =>
      _PageChatMessageFilterSheetState();
}

class _PageChatMessageFilterSheetState
    extends ConsumerState<_PageChatMessageFilterSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(pageChatMessageFilterProvider(widget.conversationId)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.l10n.chat_messages_filter_sheet_title,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: widget.l10n.chat_app_bar_search_messages,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) {
                ref
                    .read(
                      pageChatMessageFilterProvider(widget.conversationId)
                          .notifier,
                    )
                    .state = v;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    _controller.clear();
                    ref
                        .read(
                          pageChatMessageFilterProvider(widget.conversationId)
                              .notifier,
                        )
                        .state = '';
                  },
                  child: Text(widget.l10n.chat_messages_filter_clear),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(widget.l10n.chat_messages_filter_done),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
