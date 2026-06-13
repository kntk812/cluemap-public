import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cluemap/features/agent/class/class_agent_chat.dart';
import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/features/agent/component/sidebar/agent_chat_tile.dart';
import 'package:intl/intl.dart';

class AgentChatHistory extends ConsumerWidget {
  const AgentChatHistory({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 0. Watch agent chats from provider
    final agentChats = ref.watch(agentChatsProvider);

    // 1. Sort data by updatedAt desc and filter empty chats
    final sortedChats = List<AgentChat>.from(agentChats)
      ..removeWhere((chat) => chat.messages.isEmpty)
      ..sort((a, b) =>
          (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));

    // 2. Group data by date label
    final List<dynamic> displayItems = [];
    String? lastDateLabel;

    for (final chat in sortedChats) {
      if (chat.updatedAt == null) continue;
      final label = _getDateLabel(chat.updatedAt!);
      if (label != lastDateLabel) {
        displayItems.add(label);
        lastDateLabel = label;
      }
      displayItems.add(chat);
    }

    return Column(
      children: displayItems.map((item) {
        if (item is String) {
          return _buildDateHeader(context, item);
        } else if (item is AgentChat) {
          return AgentChatTile(chat: item);
        }
        return const SizedBox.shrink();
      }).toList(),
    );
  }

  String _getDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final targetDate = DateTime(date.year, date.month, date.day);

    final dateStr = DateFormat('yyyy年M月d日').format(date);

    if (targetDate == today) {
      return '今日 - $dateStr';
    } else if (targetDate == yesterday) {
      return '昨日 - $dateStr';
    } else {
      return dateStr;
    }
  }

  Widget _buildDateHeader(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF7F8A8A),
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}
