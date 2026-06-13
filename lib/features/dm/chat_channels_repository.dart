import 'package:supabase_flutter/supabase_flutter.dart';

/// One row from `chat_channels`.
class ChatChannelRow {
  const ChatChannelRow({
    required this.id,
    required this.conversationId,
    required this.name,
    required this.isDefault,
    required this.sortOrder,
  });

  final String id;
  final String conversationId;
  final String name;
  final bool isDefault;
  final int sortOrder;

  static ChatChannelRow fromMap(Map<String, dynamic> row) {
    final sort = row['sort_order'];
    return ChatChannelRow(
      id: row['id']?.toString() ?? '',
      conversationId: row['conversation_id']?.toString() ?? '',
      name: row['name']?.toString() ?? '',
      isDefault: row['is_default'] == true,
      sortOrder: sort is int ? sort : int.tryParse(sort?.toString() ?? '') ?? 0,
    );
  }
}

class ChatChannelsRepository {
  ChatChannelsRepository(this._client);

  final SupabaseClient _client;

  /// Channels for a group conversation, [sort_order] ascending.
  Future<List<ChatChannelRow>> listChannels(String conversationId) async {
    final response = await _client
        .from('chat_channels')
        .select('id, conversation_id, name, is_default, sort_order')
        .eq('conversation_id', conversationId)
        .order('sort_order', ascending: true);

    final list = response as List<dynamic>;
    return list
        .map((e) => ChatChannelRow.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
