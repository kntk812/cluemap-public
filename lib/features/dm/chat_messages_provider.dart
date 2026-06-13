import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/features/dm/chat_channels_repository.dart';
import 'package:cluemap/features/dm/chat_conversations_repository.dart';
import 'package:cluemap/features/dm/chat_list_provider.dart';
import 'package:cluemap/features/dm/local/chat_local_store.dart';
import 'package:cluemap/features/dm/chat_messages_repository.dart';

/// Header row for [PageChat] app bar (RLS).
final chatConversationPageHeaderProvider =
    FutureProvider.autoDispose.family<ChatConversationRow?, String>(
  (ref, conversationId) {
    return ChatConversationsRepository(Supabase.instance.client)
        .fetchConversationById(conversationId);
  },
);

/// Channels for a group conversation (RLS).
final chatChannelsProvider =
    FutureProvider.autoDispose.family<List<ChatChannelRow>, String>(
  (ref, conversationId) {
    return ChatChannelsRepository(Supabase.instance.client)
        .listChannels(conversationId);
  },
);

/// Messages: initial SELECT + Realtime INSERT subscription, scoped by channel for groups.
@immutable
class ChatMessagesKey {
  const ChatMessagesKey({
    required this.conversationId,
    this.channelId,
    this.parentMessageId,
  });

  final String conversationId;

  /// DM: null. Group: non-null channel id.
  final String? channelId;
  final String? parentMessageId;

  @override
  bool operator ==(Object other) =>
      other is ChatMessagesKey &&
      other.conversationId == conversationId &&
      other.channelId == channelId &&
      other.parentMessageId == parentMessageId;

  @override
  int get hashCode => Object.hash(conversationId, channelId, parentMessageId);
}

final chatMessagesProvider = AsyncNotifierProvider.autoDispose
    .family<ChatMessagesNotifier, List<ChatMessageRow>, ChatMessagesKey>(
  ChatMessagesNotifier.new,
);

class ChatMessagesNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<ChatMessageRow>, ChatMessagesKey> {
  RealtimeChannel? _channel;
  RealtimeChannel? _readsChannel;

  @override
  Future<List<ChatMessageRow>> build(ChatMessagesKey arg) async {
    final client = Supabase.instance.client;
    final isar = ref.read(isarProvider);
    final localStore = isar == null ? null : ChatLocalStore(isar);
    final repo = ChatMessagesRepository(client, localStore: localStore);
    final initial = await repo.loadCachedMessages(
      arg.conversationId,
      channelId: arg.channelId,
      parentMessageId: arg.parentMessageId,
    );

    ref.onDispose(() {
      _channel?.unsubscribe();
      _channel = null;
      _readsChannel?.unsubscribe();
      _readsChannel = null;
    });

    _channel = client.channel(
      'chat_messages_${arg.conversationId}_${arg.channelId ?? 'dm'}',
    );
    _channel!
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'chat_messages',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'conversation_id',
          value: arg.conversationId,
        ),
        callback: (payload) {
          final row = ChatMessageRow.fromMap(payload.newRecord);
          _applyReplyCountIncrement(row);
          if (!_matchesScope(row)) return;
          _mergeMessage(row);
          unawaited(localStore?.upsertMessage(row));
        },
      )
      ..subscribe();

    _readsChannel = client.channel(
      'chat_message_reads_${arg.conversationId}',
    );
    _readsChannel!
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'chat_message_reads',
        callback: (payload) {
          final messageId = payload.newRecord['message_id']?.toString() ?? '';
          final readerId = payload.newRecord['user_id']?.toString() ?? '';
          if (messageId.isEmpty || readerId.isEmpty) return;
          _incrementReadCount(messageId, readerId: readerId);
        },
      )
      ..subscribe();

    unawaited(_refreshRemote(repo, fallback: initial));
    return initial;
  }

  Future<void> _refreshRemote(
    ChatMessagesRepository repo, {
    required List<ChatMessageRow> fallback,
  }) async {
    try {
      final remote = arg.parentMessageId == null
          ? await repo.fetchMessages(
              arg.conversationId,
              channelId: arg.channelId,
            )
          : await repo.fetchThreadReplies(
              arg.conversationId,
              arg.parentMessageId!,
              channelId: arg.channelId,
            );
      state = AsyncData(remote);
    } catch (_) {
      if (fallback.isNotEmpty) {
        state = AsyncData(fallback);
      }
    }
  }

  bool _matchesScope(ChatMessageRow row) {
    if (arg.parentMessageId != null) {
      return row.parentMessageId == arg.parentMessageId &&
          row.channelId == arg.channelId;
    }
    if (arg.channelId != null) {
      return row.channelId == arg.channelId && row.parentMessageId == null;
    }
    return row.channelId == null && row.parentMessageId == null;
  }

  void _mergeMessage(ChatMessageRow row) {
    final current = state.valueOrNull ?? <ChatMessageRow>[];
    if (current.any((m) => m.id == row.id)) return;
    final merged = [...current, row];
    merged.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    state = AsyncData(merged);
  }

  void _applyReplyCountIncrement(ChatMessageRow row) {
    final parentId = row.parentMessageId;
    if (parentId == null) return;
    if (arg.parentMessageId != null) return;
    final current = state.valueOrNull;
    if (current == null || current.isEmpty) return;
    var changed = false;
    final updated = current.map((m) {
      if (m.id != parentId) return m;
      changed = true;
      return m.copyWith(replyCount: m.replyCount + 1);
    }).toList(growable: false);
    if (changed) {
      state = AsyncData(updated);
    }
  }

  void _incrementReadCount(String messageId, {required String readerId}) {
    final current = state.valueOrNull;
    if (current == null || current.isEmpty) return;
    var changed = false;
    final updated = current.map((m) {
      if (m.id != messageId) return m;
      if (readerId == m.senderId) return m;
      changed = true;
      return m.copyWith(readCount: m.readCount + 1);
    }).toList(growable: false);
    if (changed) {
      state = AsyncData(updated);
    }
  }

  Future<void> sendText(String body, {String? quoteMessageId}) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    final isar = ref.read(isarProvider);
    final repo = ChatMessagesRepository(
      Supabase.instance.client,
      localStore: isar == null ? null : ChatLocalStore(isar),
    );
    final inserted = await repo.insertTextMessage(
      arg.conversationId,
      trimmed,
      channelId: arg.channelId,
      parentMessageId: arg.parentMessageId,
      quoteMessageId: quoteMessageId,
    );
    _mergeMessage(inserted);
    ref.invalidate(chatConversationsListProvider);
  }
}

/// Client-side substring filter for loaded messages on [PageChat], keyed by conversation.
final pageChatMessageFilterProvider =
    StateProvider.autoDispose.family<String, String>(
  (ref, conversationId) => '',
);
