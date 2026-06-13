import 'package:cluemap/features/agent/class/class_agent_chat.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

/// Agent の search_place 結果からマップに表示するピン用。1件以上あれば先頭1件で表示。
final agentPlacesToShowProvider = StateProvider<List<MapPlace>>((ref) => []);

// グローバル変数を廃止し、Notifierで管理
class AgentChatsNotifier extends Notifier<List<AgentChat>> {
  @override
  List<AgentChat> build() => [];

  void setChats(List<AgentChat> chats) {
    state = [...chats]; // 新しいリストを代入することで通知が飛ぶ
  }

  void addChat(AgentChat chat) {
    state = [...state, chat];
  }

  void removeChat(String chatId) {
    state = state.where((c) => c.id != chatId).toList();
  }

  void updateChat(AgentChat updatedChat) {
    state = [
      for (final chat in state)
        if (chat.id == updatedChat.id) updatedChat else chat
    ];
  }
}

final agentChatsProvider =
    NotifierProvider<AgentChatsNotifier, List<AgentChat>>(
        AgentChatsNotifier.new);

final selectedAgentChatIdProvider = StateProvider<String?>((ref) => null);

final isarProvider = StateProvider<Isar?>((ref) => null);

AgentChat getCurrentAgentChat(WidgetRef ref, String chatId) {
  final chats = ref.watch(agentChatsProvider);
  return chats.firstWhere(
    (c) => c.id == chatId,
    orElse: () => AgentChat(id: '', title: '', messages: []),
  );
}

/// Creates a new chat and sets it as current. Returns the new chat id.
String createNewAgentChat(WidgetRef ref) {
  final newChat = AgentChat(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    title: '',
    pin: false,
    updatedAt: DateTime.now(),
    summary: '',
    messages: [],
  );
  ref.read(agentChatsProvider.notifier).addChat(newChat);
  return newChat.id;
}

/// Appends or updates a user message in the current (or given) chat.
/// If [messageId] is provided and exists, later messages are removed and that message is updated.
Future<void> sendAgentMessage(
  WidgetRef ref, {
  required String chatId,
  String? messageId,
  String? text,
  List<MultiImageFile>? imageFiles,
}) async {
  if (text == null && (imageFiles == null || imageFiles.isEmpty)) return;

  final isar = ref.read(isarProvider);
  if (isar == null) {
    return;
  }

  final chats = ref.read(agentChatsProvider);

  if (chatId.isEmpty || !chats.any((c) => c.id == chatId)) {
    final newChat = AgentChat(
      id: chatId.isNotEmpty
          ? chatId
          : DateTime.now().millisecondsSinceEpoch.toString(),
      title: '',
      updatedAt: DateTime.now(),
      messages: [],
    );
    // Isar save
    await isar.writeTxn(() async {
      await isar.agentChats.put(newChat);
    });

    ref.read(agentChatsProvider.notifier).addChat(newChat);
    chatId = newChat.id;
  }

  // Reload chats as it might have been updated
  final currentChats = ref.read(agentChatsProvider);
  final chat = currentChats.lastWhere((c) => c.id == chatId);
  final messageIndex = messageId != null
      ? chat.messages.indexWhere((m) => m.id == messageId)
      : -1;

  AgentMessage? messageToSave;

  if (messageId == null || messageIndex == -1) {
    messageToSave = AgentMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'user',
      message: text ?? '',
      imageFiles: imageFiles ?? const [],
      sendAt: DateTime.now(),
    );
    chat.messages.add(messageToSave);
  } else {
    removeMessagesAfter(chat.messages, messageId);
    final existing = chat.messages[messageIndex];
    messageToSave = AgentMessage(
      id: existing.id,
      userId: existing.userId,
      message: text ?? existing.message,
      imageFiles: imageFiles ?? existing.imageFiles,
      response: existing.response,
      sendAt: existing.sendAt,
      isError: existing.isError,
    );
    chat.messages[messageIndex] = messageToSave;
  }

  // Update messageIds and save to Isar
  chat.messageIds = chat.messages.map((m) => m.id).toList();

  await isar.writeTxn(() async {
    await isar.agentMessages.put(messageToSave!);
    await isar.agentChats.put(chat);
  });

  // Force notify listeners that the chat inside the list has changed
  // (Since we mutated the object inside the list, we need to trigger an update)
  // Or better, use immutable updates in Notifier, but for now:
  ref.read(agentChatsProvider.notifier).setChats(currentChats);
}
