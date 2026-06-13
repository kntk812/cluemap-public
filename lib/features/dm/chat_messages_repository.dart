import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cluemap/features/dm/local/chat_local_store.dart';

/// One row from `chat_messages`.
class ChatMessageRow {
  const ChatMessageRow({
    required this.id,
    required this.conversationId,
    this.channelId,
    this.parentMessageId,
    this.quoteMessageId,
    this.quotePreview,
    required this.senderId,
    this.senderIconPath,
    required this.content,
    required this.createdAt,
    this.replyCount = 0,
    this.readCount = 0,
  });

  final String id;
  final String conversationId;

  /// DM: null. Group: channel uuid.
  final String? channelId;
  final String? parentMessageId;
  final String? quoteMessageId;
  final ChatQuotePreview? quotePreview;
  final String senderId;
  final String? senderIconPath;
  final Map<String, dynamic> content;
  final DateTime createdAt;
  final int replyCount;
  final int readCount;

  static DateTime _parseTs(dynamic v) {
    if (v is DateTime) return v;
    final s = v?.toString() ?? '';
    return DateTime.tryParse(s) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  static ChatMessageRow fromMap(Map<String, dynamic> row) {
    final rawContent = row['content'];
    final content = rawContent is Map<String, dynamic>
        ? rawContent
        : <String, dynamic>{};
    final rawChannel = row['channel_id'];
    String? channelId;
    if (rawChannel != null) {
      final s = rawChannel.toString();
      if (s.isNotEmpty) channelId = s;
    }
    final rawParent = row['parent_message_id'];
    String? parentMessageId;
    if (rawParent != null) {
      final s = rawParent.toString();
      if (s.isNotEmpty) parentMessageId = s;
    }
    final rawQuote = row['quote_message_id'];
    String? quoteMessageId;
    if (rawQuote != null) {
      final s = rawQuote.toString();
      if (s.isNotEmpty) quoteMessageId = s;
    }
    ChatQuotePreview? quotePreview;
    final rawQuotePreview = row['quote_message'];
    if (rawQuotePreview is Map) {
      quotePreview = ChatQuotePreview.fromMap(
        Map<String, dynamic>.from(rawQuotePreview),
      );
    }
    String? senderIconPath;
    final rawSender = row['sender'];
    if (rawSender is Map) {
      final senderMap = Map<String, dynamic>.from(rawSender);
      final rawIcon = senderMap['icon']?.toString().trim();
      if (rawIcon != null && rawIcon.isNotEmpty) {
        senderIconPath = rawIcon;
      }
    }
    final rawReplyCount = row['reply_count'];
    final replyCount = rawReplyCount is num ? rawReplyCount.toInt() : 0;
    final senderId = row['sender_id']?.toString() ?? '';
    final readCount = _peerReadCount(row['chat_message_reads'], senderId);
    return ChatMessageRow(
      id: row['id']?.toString() ?? '',
      conversationId: row['conversation_id']?.toString() ?? '',
      channelId: channelId,
      parentMessageId: parentMessageId,
      quoteMessageId: quoteMessageId,
      quotePreview: quotePreview,
      senderId: senderId,
      senderIconPath: senderIconPath,
      content: content,
      createdAt: _parseTs(row['created_at']),
      replyCount: replyCount,
      readCount: readCount,
    );
  }

  ChatMessageRow copyWith({int? replyCount, int? readCount}) {
    return ChatMessageRow(
      id: id,
      conversationId: conversationId,
      channelId: channelId,
      parentMessageId: parentMessageId,
      quoteMessageId: quoteMessageId,
      quotePreview: quotePreview,
      senderId: senderId,
      senderIconPath: senderIconPath,
      content: content,
      createdAt: createdAt,
      replyCount: replyCount ?? this.replyCount,
      readCount: readCount ?? this.readCount,
    );
  }

  /// Read receipts from users other than the message sender (for "既読" on own messages).
  static int _peerReadCount(dynamic rawReads, String senderId) {
    if (rawReads is! List || senderId.isEmpty) return 0;
    var count = 0;
    for (final item in rawReads) {
      if (item is! Map) continue;
      final readerId = item['user_id']?.toString() ?? '';
      if (readerId.isNotEmpty && readerId != senderId) {
        count++;
      }
    }
    return count;
  }

  /// Text body when `content` matches `{"type":"text","body":"..."}`.
  String get textBody {
    if (content['type'] == 'text') {
      return content['body']?.toString() ?? '';
    }
    return '';
  }
}

class ChatQuotePreview {
  const ChatQuotePreview({
    required this.id,
    required this.senderId,
    required this.content,
  });

  final String id;
  final String senderId;
  final Map<String, dynamic> content;

  static ChatQuotePreview fromMap(Map<String, dynamic> row) {
    final rawContent = row['content'];
    return ChatQuotePreview(
      id: row['id']?.toString() ?? '',
      senderId: row['sender_id']?.toString() ?? '',
      content: rawContent is Map<String, dynamic>
          ? rawContent
          : <String, dynamic>{},
    );
  }

  String get textBody {
    if (content['type'] == 'text') {
      return content['body']?.toString() ?? '';
    }
    return '';
  }
}

class ChatMessagesRepository {
  ChatMessagesRepository(this._client, {this.localStore});

  final SupabaseClient _client;
  final ChatLocalStore? localStore;

  /// Top-level timeline messages oldest-first (RLS: members only).
  /// [channelId] null: DM messages only (`channel_id` IS NULL).
  /// Non-null: that channel (group).
  Future<List<ChatMessageRow>> fetchMessages(
    String conversationId, {
    String? channelId,
  }) async {
    var query = _client
        .from('chat_messages')
        .select(
          'id, conversation_id, channel_id, parent_message_id, quote_message_id, sender_id, sender:sender_id(icon), content, created_at, quote_message:quote_message_id(id,sender_id,content), chat_message_reads(user_id)',
        )
        .eq('conversation_id', conversationId)
        .isFilter('parent_message_id', null);

    if (channelId != null) {
      query = query.eq('channel_id', channelId);
    } else {
      query = query.isFilter('channel_id', null);
    }

    final response = await query.order('created_at', ascending: true);

    final list = (response as List<dynamic>)
        .map((e) => ChatMessageRow.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final enriched = await _attachReplyCounts(conversationId, list);
    await localStore?.saveMessages(conversationId, enriched);
    return enriched;
  }

  /// Replies for one root message oldest-first.
  Future<List<ChatMessageRow>> fetchThreadReplies(
    String conversationId,
    String rootMessageId, {
    String? channelId,
  }) async {
    var query = _client
        .from('chat_messages')
        .select(
          'id, conversation_id, channel_id, parent_message_id, quote_message_id, sender_id, sender:sender_id(icon), content, created_at, quote_message:quote_message_id(id,sender_id,content), chat_message_reads(user_id)',
        )
        .eq('conversation_id', conversationId)
        .eq('parent_message_id', rootMessageId);

    if (channelId != null) {
      query = query.eq('channel_id', channelId);
    } else {
      query = query.isFilter('channel_id', null);
    }

    final response = await query.order('created_at', ascending: true);
    final list = response as List<dynamic>;
    final rows = list
        .map((e) => ChatMessageRow.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    for (final row in rows) {
      await localStore?.upsertMessage(row);
    }
    return rows;
  }

  Future<List<ChatMessageRow>> loadCachedMessages(
    String conversationId, {
    String? channelId,
    String? parentMessageId,
  }) async {
    return localStore?.loadMessages(
          conversationId,
          channelId: channelId,
          parentMessageId: parentMessageId,
        ) ??
        const <ChatMessageRow>[];
  }

  Future<ChatMessageRow?> fetchMessageById(String messageId) async {
    final response = await _client
        .from('chat_messages')
        .select(
          'id, conversation_id, channel_id, parent_message_id, quote_message_id, sender_id, sender:sender_id(icon), content, created_at, quote_message:quote_message_id(id,sender_id,content), chat_message_reads(user_id)',
        )
        .eq('id', messageId)
        .maybeSingle();
    if (response == null) return null;
    final row = ChatMessageRow.fromMap(Map<String, dynamic>.from(response as Map));
    await localStore?.upsertMessage(row);
    return row;
  }

  /// Inserts a text message; returns the inserted row.
  /// [channelId] required for group conversations; omit for DM.
  Future<ChatMessageRow> insertTextMessage(
    String conversationId,
    String body, {
    String? channelId,
    String? parentMessageId,
    String? quoteMessageId,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    final payload = <String, dynamic>{
      'conversation_id': conversationId,
      'sender_id': uid,
      'content': {'type': 'text', 'body': body},
    };
    if (channelId != null) {
      payload['channel_id'] = channelId;
    }
    if (parentMessageId != null) {
      payload['parent_message_id'] = parentMessageId;
    }
    if (quoteMessageId != null) {
      payload['quote_message_id'] = quoteMessageId;
    }
    final response = await _client.from('chat_messages').insert(payload).select(
          'id, conversation_id, channel_id, parent_message_id, quote_message_id, sender_id, sender:sender_id(icon), content, created_at, quote_message:quote_message_id(id,sender_id,content), chat_message_reads(user_id)',
        ).single();

    final row = ChatMessageRow.fromMap(
      Map<String, dynamic>.from(response as Map),
    );
    await localStore?.upsertMessage(row);
    return row;
  }

  Future<List<ChatMessageRow>> _attachReplyCounts(
    String conversationId,
    List<ChatMessageRow> rows,
  ) async {
    if (rows.isEmpty) return rows;
    final rootIds = rows.map((r) => r.id).toList(growable: false);
    final data = await _client.rpc(
      'chat_reply_counts',
      params: {
        'p_conversation_id': conversationId,
        'p_root_ids': rootIds,
      },
    );
    final counts = <String, int>{};
    for (final item in (data as List<dynamic>)) {
      final map = Map<String, dynamic>.from(item as Map);
      final id = map['root_message_id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final value = map['reply_count'];
      counts[id] = value is num ? value.toInt() : 0;
    }
    return rows
        .map((row) => row.copyWith(replyCount: counts[row.id] ?? 0))
        .toList(growable: false);
  }

  /// Sets `chat_members.last_read_at` for the current user (RLS: own row).
  Future<void> markConversationRead(String conversationId) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;
    await _client.from('chat_members').update({
      'last_read_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('conversation_id', conversationId).eq('user_id', uid);
  }

  /// Inserts read receipts for root + replies currently visible to the user.
  Future<void> markMessagesRead(String conversationId) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;
    final rows = await _client
        .from('chat_messages')
        .select('id, sender_id')
        .eq('conversation_id', conversationId);
    final payload = (rows as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((row) => row['sender_id']?.toString() != uid)
        .map((row) => row['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .map(
          (id) => <String, dynamic>{
            'message_id': id,
            'user_id': uid,
          },
        )
        .toList(growable: false);
    if (payload.isEmpty) return;
    await _client.from('chat_message_reads').upsert(payload);
  }
}
