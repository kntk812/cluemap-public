import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/features/agent/class/class_agent_chat.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/agent/state_agent.dart';

class AgentChatTile extends ConsumerWidget {
  const AgentChatTile({
    super.key,
    required this.chat,
  });

  final AgentChat chat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedChatId = ref.watch(selectedAgentChatIdProvider);
    final isSelected = selectedChatId == chat.id;

    return GestureDetector(
      onLongPress: () => _showBottomSheet(context, ref),
      child: InkWell(
        onTap: () {
          ref.read(selectedAgentChatIdProvider.notifier).state = chat.id;
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(8),
        splashColor: Theme.of(context).colorScheme.onSurfaceVariant.op10,
        highlightColor: Theme.of(context).colorScheme.onSurfaceVariant.op05,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.onSurfaceVariant.op05
                : Colors.transparent,
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  chat.title.isEmpty ? '名称未設定' : chat.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (chat.pin) ...[
                const SizedBox(width: 8),
                const Icon(
                  Symbols.keep,
                  size: 20,
                  fill: 1,
                  color: Color(0xFF7F8A8A),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                // Handle bar
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: lightGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                // Options
                _buildOption(
                  context,
                  icon: Symbols.edit,
                  label: '名前を変更する',
                  onTap: () => _renameChat(context, ref),
                ),
                _buildOption(
                  context,
                  icon: Symbols.delete_rounded,
                  label: '削除する',
                  labelColor: const Color(0xFFF11C1C),
                  iconColor: const Color(0xFFF11C1C),
                  onTap: () => _deleteChat(context, ref),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _renameChat(BuildContext context, WidgetRef ref) async {
    Navigator.pop(context); // Close bottom sheet
    final controller = TextEditingController(text: chat.title);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('名前を変更'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'チャットのタイトル'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('変更'),
          ),
        ],
      ),
    );

    if (newTitle != null && newTitle.isNotEmpty && newTitle != chat.title) {
      final isar = ref.read(isarProvider);
      if (isar != null) {
        await isar.writeTxn(() async {
          chat.title = newTitle;
          await isar.agentChats.put(chat);
        });

        // Update Notifier
        ref.read(agentChatsProvider.notifier).updateChat(chat);
      }
    }
  }

  Future<void> _deleteChat(BuildContext context, WidgetRef ref) async {
    Navigator.pop(context); // Close bottom sheet
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('チャットを削除'),
        content: const Text('このチャットを削除してもよろしいですか？\nこの操作は取り消せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final isar = ref.read(isarProvider);
      if (isar != null) {
        await isar.writeTxn(() async {
          // Delete messages
          if (chat.messageIds.isNotEmpty) {
            await isar.agentMessages
                .filter()
                .anyOf(chat.messageIds, (q, String id) => q.idEqualTo(id))
                .deleteAll();
          }
          // Delete chat
          await isar.agentChats.delete(chat.isarId);
        });

        // Update Notifier
        ref.read(agentChatsProvider.notifier).removeChat(chat.id);

        // Clear selection if needed
        if (ref.read(selectedAgentChatIdProvider) == chat.id) {
          ref.read(selectedAgentChatIdProvider.notifier).state = null;
        }
      }
    }
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? labelColor,
    Color? iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: iconColor ?? black,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: labelColor ?? black,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
