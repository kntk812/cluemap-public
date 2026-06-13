import 'package:supabase_flutter/supabase_flutter.dart';

class ChatFolderRow {
  const ChatFolderRow({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final int sortOrder;

  static ChatFolderRow fromMap(Map<String, dynamic> row) {
    return ChatFolderRow(
      id: row['id']?.toString() ?? '',
      name: row['name']?.toString() ?? '',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChatFoldersRepository {
  ChatFoldersRepository(this._client);

  final SupabaseClient _client;

  Future<List<ChatFolderRow>> listFoldersForCurrentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];

    final response = await _client
        .from('chat_folders')
        .select('id, name, sort_order')
        .order('sort_order', ascending: true);

    final raw = (response as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return raw.map((row) => ChatFolderRow.fromMap(row)).toList();
  }

  Future<void> createFolder(String name) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Folder name is required');
    }
    await _client.from('chat_folders').insert({
      'owner_user_id': uid,
      'name': trimmed,
    });
  }

  Future<void> deleteFolder(String folderId) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    final trimmedId = folderId.trim();
    if (trimmedId.isEmpty) {
      throw ArgumentError('folderId is required');
    }
    await _client.from('chat_folders').delete().eq('id', trimmedId);
  }
}
