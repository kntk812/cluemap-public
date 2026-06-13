import 'package:cluemap/features/agent/class/class_agent_chat.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/dm/local/chat_cached_conversation.dart';
import 'package:cluemap/features/dm/local/chat_cached_message.dart';
import 'package:cluemap/features/agent/state_agent.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

/// Loads saved history and initializes agent chat state.
Future<void> initializeAgentChat(ProviderContainer container) async {
  final dir = await getApplicationDocumentsDirectory();

  // Check if Isar is already open to avoid errors
  final isar = Isar.getInstance() ??
      await Isar.open(
        [
          AgentChatSchema,
          AgentMessageSchema,
          ChatCachedConversationSchema,
          ChatCachedMessageSchema,
        ],
        directory: dir.path,
      );

  container.read(isarProvider.notifier).state = isar;

  // Load all chats
  // Sort by updatedAt desc
  final chats = await isar.agentChats.where().sortByUpdatedAtDesc().findAll();

  debugPrint('Isar initialized. Loaded ${chats.length} chats.');

  // Hydrate messages for each chat (populating the @ignore messages field)
  for (final chat in chats) {
    if (chat.messageIds.isNotEmpty) {
      // Fetch messages that match the IDs
      final msgs = await isar.agentMessages
          .filter()
          .anyOf(chat.messageIds, (q, String id) => q.idEqualTo(id))
          .findAll();

      debugPrint(
          'Chat ${chat.id}: Found ${msgs.length} messages for ${chat.messageIds.length} IDs.');

      // Create a map for O(1) lookup
      final msgMap = {for (var m in msgs) m.id: m};

      // Reconstruct the messages list in the correct order
      chat.messages = chat.messageIds
          .map((id) => msgMap[id])
          .whereType<AgentMessage>()
          .toList();
    } else {
      debugPrint('Chat ${chat.id}: No messages.');
    }
  }

  // Update in-memory state via Notifier
  container.read(agentChatsProvider.notifier).setChats(chats);
  debugPrint('Agent chats state updated.');
}
