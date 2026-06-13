import 'package:flutter/material.dart';

import 'package:cluemap/features/dm/chat_messages_repository.dart';

/// Corner grouping for consecutive bubbles from the same sender.
enum ChatBubbleGroupPosition {
  single,
  first,
  middle,
  last,
}

sealed class ChatTimelineItem {
  const ChatTimelineItem();
}

class ChatDateSeparatorItem extends ChatTimelineItem {
  const ChatDateSeparatorItem(this.day);

  final DateTime day;
}

class ChatMessageTimelineItem extends ChatTimelineItem {
  const ChatMessageTimelineItem({
    required this.message,
    required this.position,
    required this.gapAbove,
  });

  final ChatMessageRow message;
  final ChatBubbleGroupPosition position;

  /// 2 when stacked with the previous non-quote bubble from the same sender; else 8.
  final double gapAbove;
}

class ChatBubbleLayout {
  ChatBubbleLayout._();

  static const double gapNormal = 8;
  static const double gapConsecutive = 2;
  static const double gapQuoteToBody = 2;
  static const double gapQuoteDividerToBubble = 8;
  static const double gapMetaToBubble = 2;
  static const double radiusLarge = 20;
  static const double radiusSmall = 6;

  static bool isQuoteMessage(ChatMessageRow message) {
    return message.quoteMessageId != null;
  }

  static bool sameCalendarDay(DateTime a, DateTime b) {
    final al = a.toLocal();
    final bl = b.toLocal();
    return al.year == bl.year && al.month == bl.month && al.day == bl.day;
  }

  static bool canGroup(ChatMessageRow earlier, ChatMessageRow later) {
    if (earlier.senderId != later.senderId) return false;
    if (isQuoteMessage(earlier) || isQuoteMessage(later)) return false;
    if (!sameCalendarDay(earlier.createdAt, later.createdAt)) return false;
    return true;
  }

  static ChatBubbleGroupPosition groupPosition(
    List<ChatMessageRow> messages,
    int index,
  ) {
    final current = messages[index];
    if (isQuoteMessage(current)) return ChatBubbleGroupPosition.single;

    final groupsWithPrevious =
        index > 0 && canGroup(messages[index - 1], current);
    final groupsWithNext = index < messages.length - 1 &&
        canGroup(current, messages[index + 1]);

    if (!groupsWithPrevious && !groupsWithNext) {
      return ChatBubbleGroupPosition.single;
    }
    if (!groupsWithPrevious && groupsWithNext) {
      return ChatBubbleGroupPosition.first;
    }
    if (groupsWithPrevious && groupsWithNext) {
      return ChatBubbleGroupPosition.middle;
    }
    return ChatBubbleGroupPosition.last;
  }

  static List<ChatTimelineItem> buildTimeline(List<ChatMessageRow> messages) {
    if (messages.isEmpty) return const [];

    final items = <ChatTimelineItem>[];
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      if (i == 0 ||
          !sameCalendarDay(messages[i - 1].createdAt, message.createdAt)) {
        items.add(ChatDateSeparatorItem(message.createdAt.toLocal()));
      }

      final groupsWithPrevious =
          i > 0 && canGroup(messages[i - 1], message);
      items.add(
        ChatMessageTimelineItem(
          message: message,
          position: groupPosition(messages, i),
          gapAbove: groupsWithPrevious ? gapConsecutive : gapNormal,
        ),
      );
    }
    return items;
  }

  /// Quote frame above the body bubble (bottom-inner corner is small).
  static BorderRadius quoteBorderRadius({required bool isMine}) {
    const large = Radius.circular(radiusLarge);
    const small = Radius.circular(radiusSmall);
    if (isMine) {
      return const BorderRadius.only(
        topLeft: large,
        topRight: large,
        bottomLeft: large,
        bottomRight: small,
      );
    }
    return const BorderRadius.only(
      topLeft: large,
      topRight: large,
      bottomLeft: small,
      bottomRight: large,
    );
  }

  static BorderRadius borderRadius({
    required bool isMine,
    required ChatBubbleGroupPosition position,
  }) {
    const large = Radius.circular(radiusLarge);
    const small = Radius.circular(radiusSmall);

    if (position == ChatBubbleGroupPosition.single) {
      return const BorderRadius.all(large);
    }

    if (isMine) {
      return switch (position) {
        ChatBubbleGroupPosition.first => const BorderRadius.only(
            topLeft: large,
            topRight: large,
            bottomLeft: large,
            bottomRight: small,
          ),
        ChatBubbleGroupPosition.middle => const BorderRadius.only(
            topLeft: large,
            topRight: small,
            bottomLeft: large,
            bottomRight: small,
          ),
        ChatBubbleGroupPosition.last => const BorderRadius.only(
            topLeft: large,
            topRight: small,
            bottomLeft: large,
            bottomRight: large,
          ),
        ChatBubbleGroupPosition.single => const BorderRadius.all(large),
      };
    }

    return switch (position) {
      ChatBubbleGroupPosition.first => const BorderRadius.only(
          topLeft: large,
          topRight: large,
          bottomLeft: small,
          bottomRight: large,
        ),
      ChatBubbleGroupPosition.middle => const BorderRadius.only(
          topLeft: small,
          topRight: large,
          bottomLeft: small,
          bottomRight: large,
        ),
      ChatBubbleGroupPosition.last => const BorderRadius.only(
          topLeft: small,
          topRight: large,
          bottomLeft: large,
          bottomRight: large,
        ),
      ChatBubbleGroupPosition.single => const BorderRadius.all(large),
    };
  }
}
