import 'package:supabase_flutter/supabase_flutter.dart';

class ChatFolderItemRow {
  const ChatFolderItemRow({
    required this.folderId,
    required this.conversationId,
    required this.sortOrder,
  });

  final String folderId;
  final String conversationId;
  final int sortOrder;

  static ChatFolderItemRow fromMap(Map<String, dynamic> row) {
    return ChatFolderItemRow(
      folderId: row['folder_id']?.toString() ?? '',
      conversationId: row['conversation_id']?.toString() ?? '',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChatFolderItemsRepository {
  ChatFolderItemsRepository(this._client);

  final SupabaseClient _client;

  Future<List<ChatFolderItemRow>> listFolderItemsForCurrentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];

    final response = await _client
        .from('chat_folder_items')
        .select('folder_id, conversation_id, sort_order')
        .order('sort_order', ascending: true);

    final raw = (response as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return raw.map((row) => ChatFolderItemRow.fromMap(row)).toList();
  }
}