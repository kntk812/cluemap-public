import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:cluemap/features/dm/local/chat_local_store.dart';

/// One row from `chat_conversations` plus optional DM peer profile from `users`.
class ChatConversationRow {
  const ChatConversationRow({
    required this.id,
    required this.kind,
    this.name,
    this.dmUserLow,
    this.dmUserHigh,
    this.lastMessageAt,
    this.lastMessagePreview,
    this.peerProfile,
    this.unreadCount = 0,
    this.memberCount,
  });

  final String id;
  final String kind;
  final String? name;
  final String? dmUserLow;
  final String? dmUserHigh;
  final DateTime? lastMessageAt;
  final String? lastMessagePreview;

  /// For `kind == 'dm'`, the other participant's `users` row (subset).
  final Map<String, dynamic>? peerProfile;

  /// Messages from others after [last_read_at] on `chat_members` (from RPC).
  final int unreadCount;

  /// For `kind == 'group'`, number of rows in `chat_members` for this conversation.
  final int? memberCount;

  static DateTime? _parseTs(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    final s = v.toString();
    if (s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  static ChatConversationRow fromMap(
    Map<String, dynamic> row, {
    Map<String, dynamic>? peerProfile,
    int unreadCount = 0,
    int? memberCount,
  }) {
    return ChatConversationRow(
      id: row['id']?.toString() ?? '',
      kind: row['kind']?.toString() ?? '',
      name: row['name'] as String?,
      dmUserLow: row['dm_user_low']?.toString(),
      dmUserHigh: row['dm_user_high']?.toString(),
      lastMessageAt: _parseTs(row['last_message_at']),
      lastMessagePreview: row['last_message_preview'] as String?,
      peerProfile: peerProfile,
      unreadCount: unreadCount,
      memberCount: memberCount,
    );
  }
}

/// Subset of `users` for the new-chat participant picker.
class ChatUserPickerRow {
  const ChatUserPickerRow({
    required this.id,
    this.handle,
    this.name,
    this.icon,
  });

  final String id;
  final String? handle;
  final String? name;
  final String? icon;

  static ChatUserPickerRow fromMap(Map<String, dynamic> row) {
    return ChatUserPickerRow(
      id: row['id']?.toString() ?? '',
      handle: row['handle'] as String?,
      name: row['name'] as String?,
      icon: row['icon'] as String?,
    );
  }
}

/// Supabase access for the signed-in user's conversation list (RLS on `chat_conversations`).
class ChatConversationsRepository {
  ChatConversationsRepository(this._client, {this.localStore});

  final SupabaseClient _client;
  final ChatLocalStore? localStore;

  /// Conversations visible to the current user, newest activity first.
  Future<List<ChatConversationRow>> listConversationsForCurrentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];

    final response = await _client
        .from('chat_conversations')
        .select(
          'id, kind, name, last_message_at, last_message_preview, dm_user_low, dm_user_high, updated_at',
        )
        .order('last_message_at', ascending: false, nullsFirst: false)
        .order('updated_at', ascending: false);

    final raw = (response as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final peerIds = <String>{};
    for (final row in raw) {
      final kind = row['kind']?.toString() ?? '';
      if (kind != 'dm') continue;
      final low = row['dm_user_low']?.toString();
      final high = row['dm_user_high']?.toString();
      if (low == null || high == null) continue;
      peerIds.add(low == uid ? high : low);
    }

    final profiles = <String, Map<String, dynamic>>{};
    if (peerIds.isNotEmpty) {
      final users = await _client
          .from('users')
          .select('id, handle, name, icon')
          .inFilter('id', peerIds.toList());
      for (final u in users as List<dynamic>) {
        final m = Map<String, dynamic>.from(u as Map);
        final id = m['id']?.toString() ?? '';
        if (id.isNotEmpty) profiles[id] = m;
      }
    }

    final conversationIds = raw
        .map((row) => row['id']?.toString())
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toList();

    final unreadById = await _fetchUnreadCounts(conversationIds);

    final groupIds = raw
        .where((row) => row['kind']?.toString() == 'group')
        .map((row) => row['id']?.toString())
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet();
    final memberCounts = await _memberCountsByConversationId(groupIds);

    final rows = raw.map((row) {
      final kind = row['kind']?.toString() ?? '';
      Map<String, dynamic>? peer;
      if (kind == 'dm') {
        final low = row['dm_user_low']?.toString();
        final high = row['dm_user_high']?.toString();
        if (low != null && high != null) {
          final peerId = low == uid ? high : low;
          peer = profiles[peerId];
        }
      }
      final id = row['id']?.toString() ?? '';
      final memberCount =
          kind == 'group' ? (memberCounts[id] ?? 0) : null;
      return ChatConversationRow.fromMap(
        row,
        peerProfile: peer,
        unreadCount: unreadById[id] ?? 0,
        memberCount: memberCount,
      );
    }).toList();
    await localStore?.saveConversations(rows);
    return rows;
  }

  Future<List<ChatConversationRow>> loadCachedConversations() async {
    return localStore?.loadConversations() ?? const <ChatConversationRow>[];
  }

  Future<Map<String, int>> _memberCountsByConversationId(
    Set<String> groupConversationIds,
  ) async {
    if (groupConversationIds.isEmpty) return {};
    final response = await _client
        .from('chat_members')
        .select('conversation_id')
        .inFilter('conversation_id', groupConversationIds.toList());
    final counts = <String, int>{};
    for (final e in response as List<dynamic>) {
      final m = Map<String, dynamic>.from(e as Map);
      final cid = m['conversation_id']?.toString() ?? '';
      if (cid.isEmpty) continue;
      counts[cid] = (counts[cid] ?? 0) + 1;
    }
    return counts;
  }

  /// Batch unread counts via `chat_unread_counts` RPC (requires DB migration).
  Future<Map<String, int>> _fetchUnreadCounts(List<String> conversationIds) async {
    if (conversationIds.isEmpty) return {};
    try {
      final response = await _client.rpc(
        'chat_unread_counts',
        params: <String, dynamic>{
          'p_conversation_ids': conversationIds,
        },
      );
      final list = response as List<dynamic>;
      final out = <String, int>{};
      for (final e in list) {
        final m = Map<String, dynamic>.from(e as Map);
        final cid = m['conversation_id']?.toString() ?? '';
        if (cid.isEmpty) continue;
        final n = m['unread_count'];
        out[cid] = n is int ? n : (n as num).toInt();
      }
      return out;
    } on PostgrestException {
      // Keep conversation list usable even if unread-count RPC is unavailable.
      return <String, int>{};
    }
  }

  /// Single conversation by id (RLS). Returns null if not visible or missing.
  Future<ChatConversationRow?> fetchConversationById(String conversationId) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;

    final response = await _client
        .from('chat_conversations')
        .select(
          'id, kind, name, last_message_at, last_message_preview, dm_user_low, dm_user_high, updated_at',
        )
        .eq('id', conversationId)
        .maybeSingle();

    if (response == null) return null;

    final row = Map<String, dynamic>.from(response);
    final kind = row['kind']?.toString() ?? '';
    Map<String, dynamic>? peer;
    if (kind == 'dm') {
      final low = row['dm_user_low']?.toString();
      final high = row['dm_user_high']?.toString();
      if (low != null && high != null) {
        final peerId = low == uid ? high : low;
        final u = await _client
            .from('users')
            .select('id, handle, name, icon')
            .eq('id', peerId)
            .maybeSingle();
        if (u != null) {
          peer = Map<String, dynamic>.from(u);
        }
      }
    }
    int? memberCount;
    if (kind == 'group') {
      final counts = await _memberCountsByConversationId({conversationId});
      memberCount = counts[conversationId] ?? 0;
    }
    final rowOut = ChatConversationRow.fromMap(
      row,
      peerProfile: peer,
      memberCount: memberCount,
    );
    await localStore?.saveConversations([rowOut]);
    return rowOut;
  }

  /// DM pair ordering to match PostgreSQL `uuid` ordering for
  /// `dm_user_low < dm_user_high` ([04_chat_ddl.sql]).
  static (String low, String high) orderedDmUsers(String a, String b) {
    final al = a.toLowerCase().trim();
    final bl = b.toLowerCase().trim();
    if (al == bl) {
      throw ArgumentError('Distinct users required');
    }
    final ba = Uuid.parse(al);
    final bb = Uuid.parse(bl);
    for (var i = 0; i < ba.length; i++) {
      if (ba[i] < bb[i]) return (al, bl);
      if (ba[i] > bb[i]) return (bl, al);
    }
    return (al, bl);
  }

  /// Users for the participant picker (excludes self). [query] filters handle/name (ilike).
  Future<List<ChatUserPickerRow>> listUsersForPicker({
    required String excludeUserId,
    String? query,
    int limit = 100,
  }) async {
    var filter = _client
        .from('users')
        .select('id, handle, name, icon')
        .neq('id', excludeUserId);

    final q = query?.trim().replaceAll(',', ' ');
    if (q != null && q.isNotEmpty) {
      final escaped = q.replaceAll('%', r'\%').replaceAll('_', r'\_');
      final pattern = '%$escaped%';
      filter = filter.or('handle.ilike.$pattern,name.ilike.$pattern');
    }

    final response = await filter.order('handle').limit(limit);
    final list = response as List<dynamic>;
    return list
        .map((e) => ChatUserPickerRow.fromMap(Map<String, dynamic>.from(e as Map)))
        .where((r) => r.id.isNotEmpty)
        .toList();
  }

  /// Creates or reuses a DM conversation for the current user and [otherUserId].
  /// Ensures both `chat_members` rows exist. Handles unique index on the DM pair.
  Future<String> createOrOpenDm(String otherUserId) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    if (otherUserId == uid) {
      throw ArgumentError('Cannot open DM with self');
    }

    final (low, high) = orderedDmUsers(uid, otherUserId);

    Future<String> existingId() async {
      final existing = await _client
          .from('chat_conversations')
          .select('id')
          .eq('kind', 'dm')
          .eq('dm_user_low', low)
          .eq('dm_user_high', high)
          .maybeSingle();
      if (existing == null) {
        throw StateError('DM pair not found after conflict');
      }
      final id = Map<String, dynamic>.from(existing)['id']?.toString() ?? '';
      if (id.isEmpty) {
        throw StateError('DM pair not found after conflict');
      }
      await _ensureChatMembersDm(conversationId: id, userIds: [low, high]);
      return id;
    }

    try {
      final inserted = await _client
          .from('chat_conversations')
          .insert(<String, dynamic>{
            'kind': 'dm',
            'dm_user_low': low,
            'dm_user_high': high,
          })
          .select('id')
          .single();
      final id = Map<String, dynamic>.from(inserted)['id']?.toString() ?? '';
      if (id.isEmpty) throw StateError('Insert returned no id');
      await _ensureChatMembersDm(conversationId: id, userIds: [low, high]);
      return id;
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        return existingId();
      }
      rethrow;
    }
  }

  Future<void> _ensureChatMembersDm({
    required String conversationId,
    required List<String> userIds,
  }) async {
    for (final userId in userIds) {
      try {
        await _client.from('chat_members').insert(<String, dynamic>{
          'conversation_id': conversationId,
          'user_id': userId,
        });
      } on PostgrestException catch (e) {
        if (e.code != '23505') rethrow;
      }
    }
  }

  /// Creates a group conversation, inserts members (self first), returns conversation id.
  /// Default channel is created by DB trigger when applied ([04_chat_triggers_realtime.sql]).
  Future<String> createGroupWithMembers(
    List<String> otherUserIds, {
    String? name,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    final others = otherUserIds.where((id) => id != uid).toSet().toList();
    if (others.isEmpty) {
      throw ArgumentError('Select at least one other member');
    }

    final inserted = await _client
        .from('chat_conversations')
        .insert(<String, dynamic>{
          'kind': 'group',
          'name': name,
        })
        .select('id')
        .single();

    final id = Map<String, dynamic>.from(inserted)['id']?.toString() ?? '';
    if (id.isEmpty) throw StateError('Insert returned no id');

    await _client.from('chat_members').insert(<String, dynamic>{
      'conversation_id': id,
      'user_id': uid,
    });

    for (final other in others) {
      await _client.from('chat_members').insert(<String, dynamic>{
        'conversation_id': id,
        'user_id': other,
      });
    }

    return id;
  }
}
