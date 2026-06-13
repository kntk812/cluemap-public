import 'dart:async';

import 'package:cluemap/features/agent/state_agent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/dm/chat_conversations_repository.dart';
import 'package:cluemap/features/dm/chat_folder_items_repository.dart';
import 'package:cluemap/features/dm/chat_folders_repository.dart';
import 'package:cluemap/features/dm/local/chat_local_store.dart';

/// Conversations for the current user (`chat_conversations` via RLS).
final chatConversationsListProvider = AsyncNotifierProvider.autoDispose<
    ChatConversationsListNotifier, List<ChatConversationRow>>(
  ChatConversationsListNotifier.new,
);

class ChatConversationsListNotifier
    extends AutoDisposeAsyncNotifier<List<ChatConversationRow>> {
  @override
  Future<List<ChatConversationRow>> build() async {
    final isar = ref.read(isarProvider);
    if (isar == null) {
      return ChatConversationsRepository(Supabase.instance.client)
          .listConversationsForCurrentUser();
    }
    final store = ChatLocalStore(isar);
    final repo = ChatConversationsRepository(
      Supabase.instance.client,
      localStore: store,
    );
    final cached = await repo.loadCachedConversations();
    unawaited(_refreshRemote(repo, fallback: cached));
    return cached;
  }

  Future<void> _refreshRemote(
    ChatConversationsRepository repo, {
    required List<ChatConversationRow> fallback,
  }) async {
    try {
      final remote = await repo.listConversationsForCurrentUser();
      state = AsyncData(remote);
    } catch (_) {
      if (fallback.isNotEmpty) {
        state = AsyncData(fallback);
      }
    }
  }
}

class ChatExplorerSection {
  const ChatExplorerSection({
    required this.folder,
    required this.conversations,
  });

  final ChatFolderRow? folder; // null if uncategorized
  final List<ChatConversationRow> conversations;
}

/// A synthesized provider that groups conversations by chat_folders and chat_folder_items.
/// It yields a list of [ChatExplorerSection], each containing a folder and its conversations.
final chatExplorerSectionsProvider =
    FutureProvider.autoDispose<List<ChatExplorerSection>>((ref) async {
  final client = Supabase.instance.client;

  final conversations = await ref.watch(chatConversationsListProvider.future);
  List<ChatFolderRow> folders = const [];
  List<ChatFolderItemRow> items = const [];
  try {
    final futures = await Future.wait([
      ChatFoldersRepository(client).listFoldersForCurrentUser(),
      ChatFolderItemsRepository(client).listFolderItemsForCurrentUser(),
    ]);
    folders = futures[0] as List<ChatFolderRow>;
    items = futures[1] as List<ChatFolderItemRow>;
  } catch (_) {
    return [
      ChatExplorerSection(
        folder: null,
        conversations: conversations,
      ),
    ];
  }

  // 2. Build maps for quick lookup
  final conversationMap = {
    for (final c in conversations) c.id: c,
  };

  // Group items by folder_id
  final itemsByFolder = <String, List<ChatFolderItemRow>>{};
  for (final item in items) {
    itemsByFolder.putIfAbsent(item.folderId, () => []).add(item);
  }
  // Sort items in each folder by sort_order
  for (final list in itemsByFolder.values) {
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  // 3. Construct sections
  final sections = <ChatExplorerSection>[];

  // Add folder sections
  for (final folder in folders) {
    final folderItems = itemsByFolder[folder.id] ?? [];
    final folderConversations = <ChatConversationRow>[];
    for (final item in folderItems) {
      final c = conversationMap[item.conversationId];
      if (c != null) {
        folderConversations.add(c);
      }
    }
    sections.add(
      ChatExplorerSection(
        folder: folder,
        conversations: folderConversations,
      ),
    );
  }

  // Add uncategorized section
  final categorizedConversationIds = items.map((i) => i.conversationId).toSet();
  final uncategorizedConversations = conversations
      .where((c) => !categorizedConversationIds.contains(c.id))
      .toList();

  if (uncategorizedConversations.isNotEmpty || sections.isEmpty) {
    sections.add(
      ChatExplorerSection(
        folder: null,
        conversations: uncategorizedConversations,
      ),
    );
  }

  return sections;
});