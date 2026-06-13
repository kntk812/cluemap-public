import 'package:isar/isar.dart';

part 'chat_cached_message.g.dart';

@collection
class ChatCachedMessage {
  ChatCachedMessage({
    required this.id,
    required this.conversationId,
    this.channelId,
    this.parentMessageId,
    required this.senderId,
    required this.contentJson,
    required this.createdAt,
  });

  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String id;

  @Index()
  String conversationId;

  String? channelId;
  String? parentMessageId;
  String senderId;
  String contentJson;
  DateTime createdAt;
}
