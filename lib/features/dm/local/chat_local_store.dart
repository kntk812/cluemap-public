import 'dart:convert';

import 'package:cluemap/features/dm/chat_conversations_repository.dart';
import 'package:cluemap/features/dm/chat_messages_repository.dart';
import 'package:cluemap/features/dm/local/chat_cached_conversation.dart';
import 'package:cluemap/features/dm/local/chat_cached_message.dart';
import 'package:isar/isar.dart';

class ChatLocalStore {
  ChatLocalStore(this._isar);

  final Isar _isar;

  Future<void> saveConversations(List<ChatConversationRow> rows) async {
    final docs = rows
        .map(
          (row) => ChatCachedConversation(
            id: row.id,
            kind: row.kind,
            name: row.name,
            lastMessagePreview: row.lastMessagePreview,
            lastMessageAt: row.lastMessageAt,
            updatedAt: row.lastMessageAt,
            unreadCount: row.unreadCount,
            memberCount: row.memberCount,
          ),
        )
        .toList(growable: false);
    await _isar.writeTxn(() async {
      await _isar.chatCachedConversations.putAll(docs);
    });
  }

  Future<List<ChatConversationRow>> loadConversations() async {
    final rows =
        await _isar.chatCachedConversations.where().sortByLastMessageAtDesc().findAll();
    return rows
        .map(
          (row) => ChatConversationRow(
            id: row.id,
            kind: row.kind,
            name: row.name,
            lastMessagePreview: row.lastMessagePreview,
            lastMessageAt: row.lastMessageAt,
            unreadCount: row.unreadCount,
            memberCount: row.memberCount,
          ),
        )
        .toList(growable: false);
  }

  Future<void> saveMessages(
    String conversationId,
    List<ChatMessageRow> rows,
  ) async {
    final docs = rows
        .map(
          (row) => ChatCachedMessage(
            id: row.id,
            conversationId: row.conversationId,
            channelId: row.channelId,
            parentMessageId: row.parentMessageId,
            senderId: row.senderId,
            contentJson: jsonEncode(row.content),
            createdAt: row.createdAt,
          ),
        )
        .toList(growable: false);
    await _isar.writeTxn(() async {
      final existing = await _isar.chatCachedMessages
          .filter()
          .conversationIdEqualTo(conversationId)
          .findAll();
      if (existing.isNotEmpty) {
        final ids = existing.map((e) => e.isarId).toList(growable: false);
        await _isar.chatCachedMessages.deleteAll(ids);
      }
      await _isar.chatCachedMessages.putAll(docs);
    });
  }

  Future<List<ChatMessageRow>> loadMessages(
    String conversationId, {
    String? channelId,
    String? parentMessageId,
  }) async {
    final query = _isar.chatCachedMessages
        .filter()
        .conversationIdEqualTo(conversationId)
        .optional(
          channelId != null,
          (q) => q.and().channelIdEqualTo(channelId),
        )
        .optional(
          channelId == null,
          (q) => q.and().channelIdIsNull(),
        )
        .optional(
          parentMessageId != null,
          (q) => q.and().parentMessageIdEqualTo(parentMessageId),
        )
        .optional(
          parentMessageId == null,
          (q) => q.and().parentMessageIdIsNull(),
        );
    final rows = await query.sortByCreatedAt().findAll();
    return rows.map(_toChatMessageRow).toList(growable: false);
  }

  Future<void> upsertMessage(ChatMessageRow row) async {
    final doc = ChatCachedMessage(
      id: row.id,
      conversationId: row.conversationId,
      channelId: row.channelId,
      parentMessageId: row.parentMessageId,
      senderId: row.senderId,
      contentJson: jsonEncode(row.content),
      createdAt: row.createdAt,
    );
    await _isar.writeTxn(() async {
      await _isar.chatCachedMessages.put(doc);
    });
  }

  ChatMessageRow _toChatMessageRow(ChatCachedMessage row) {
    return ChatMessageRow(
      id: row.id,
      conversationId: row.conversationId,
      channelId: row.channelId,
      parentMessageId: row.parentMessageId,
      senderId: row.senderId,
      content: _decodeContent(row.contentJson),
      createdAt: row.createdAt,
    );
  }

  Map<String, dynamic> _decodeContent(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}
