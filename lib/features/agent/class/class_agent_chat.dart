import 'package:isar/isar.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';

part 'class_agent_chat.g.dart';

/// One agent chat session: ordered messages and optional summary for context.
/// Logic is delegated to operation/agent_chat/ services.
@collection
class AgentChat {
  AgentChat({
    required this.id,
    required this.title,
    this.pin = false,
    this.updatedAt,
    this.summary = '',
    this.messageIds = const [],
    this.messages = const [],
  });

  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String id;
  String title;
  bool pin;
  DateTime? updatedAt;
  String summary;

  /// IDs of messages in this chat. This is persisted.
  List<String> messageIds;

  /// Full message objects, loaded on demand. Not persisted in AgentChat collection.
  @ignore
  List<AgentMessage> messages;
}
