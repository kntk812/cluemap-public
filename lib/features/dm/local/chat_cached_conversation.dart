import 'package:isar/isar.dart';

part 'chat_cached_conversation.g.dart';

@collection
class ChatCachedConversation {
  ChatCachedConversation({
    required this.id,
    required this.kind,
    this.name,
    this.lastMessagePreview,
    this.lastMessageAt,
    this.updatedAt,
    this.unreadCount = 0,
    this.memberCount,
  });

  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String id;

  String kind;
  String? name;
  String? lastMessagePreview;
  DateTime? lastMessageAt;
  DateTime? updatedAt;
  int unreadCount;
  int? memberCount;
}
