import 'package:cluemap/features/dm/chat_conversations_repository.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Display title for a conversation row (DM peer or group name).
String chatConversationTitle(
  AppLocalizations l10n,
  ChatConversationRow row,
) {
  if (row.kind == 'group') {
    final n = row.name?.trim();
    final baseName =
        (n != null && n.isNotEmpty) ? n : l10n.chat_group_default_name;
    final c = row.memberCount;
    if (c != null) {
      return l10n.chat_group_title_with_count(baseName, c);
    }
    return baseName;
  }
  final p = row.peerProfile;
  if (p != null) {
    final name = p['name'] as String?;
    final handle = p['handle'] as String?;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    if (handle != null && handle.isNotEmpty) return '@$handle';
  }
  return l10n.chat_dm_peer_unknown;
}
