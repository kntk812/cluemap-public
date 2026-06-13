import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/agent/component/chat_agent_content/chat_bubble.dart';

class AgentSheetChatList extends StatelessWidget {
  const AgentSheetChatList({
    super.key,
    required this.messages,
    required this.isGenerating,
    required this.padding,
    this.scrollController,
    required this.isShowSuggestion,
  });

  final List<AgentMessage> messages;
  final bool isGenerating;
  final EdgeInsets padding;
  final ScrollController? scrollController;

  /// 提案が表示されているかどうか（提案表示時はスクロールコントローラーを外す）
  final bool isShowSuggestion;

  @override
  Widget build(BuildContext context) {
    final bool suggestionTakesScroll = isShowSuggestion && scrollController != null;
    final ScrollController? effectiveController = suggestionTakesScroll ? null : scrollController;

    return ListView.builder(
      controller: effectiveController,
      primary: effectiveController == null,
      padding: padding,
      itemCount: messages.length + (isGenerating ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < messages.length) {
          return ChatBubble(message: messages[index]);
        }
        return const Padding(
          padding: EdgeInsets.all(16.0),
          child: Row(
            children: [
              SpinKitThreeBounce(color: Colors.black, size: 20.0),
            ],
          ),
        );
      },
    );
  }
}
