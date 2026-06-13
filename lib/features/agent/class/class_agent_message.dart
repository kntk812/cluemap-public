import 'package:isar/isar.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

part 'class_agent_message.g.dart';

// -----------------------------------------------------------------------------
// file_system.md: class_agent_message.dart — AgentMessage
// -----------------------------------------------------------------------------
// One turn: user message (+ imageFiles) and optional agent response.
// Logic lives in operation/agent_chat/.
/// Logic is delegated to services under operation/agent_chat/.
@collection
class AgentMessage {
  AgentMessage({
    required this.id,
    required this.userId,
    required this.message,
    this.imageFiles = const [],
    this.response,
    required this.sendAt,
    this.isError = false,
  });

  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String id;
  String userId;

  /// User text at send time (TextField content).
  String message;
  List<MultiImageFile> imageFiles;

  /// Agent reply; null until the agent has responded.
  String? response;
  DateTime sendAt;

  /// Whether this message represents an error response.
  bool isError;
}

/// Removes all messages after the message with [id] (e.g. when editing a prior message).
void removeMessagesAfter(List<AgentMessage> messages, String id) {
  final idx = messages.indexWhere((m) => m.id == id);
  if (idx == -1) return;
  messages.removeRange(idx + 1, messages.length);
}
