import 'package:intl/intl.dart';

String handleDisplayTitle(String? handle, String fallback) {
  final h = handle?.trim();
  if (h == null || h.isEmpty) return fallback;
  if (h.startsWith('@')) return h;
  return '@$h';
}

String? formatDmListTime(String localeName, DateTime? at) {
  if (at == null) return null;
  final local = at.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  if (day == today) {
    return DateFormat.Hm(localeName).format(local);
  }
  return DateFormat.yMMMd(localeName).format(local);
}

/// Time label beside a chat bubble (always hours:minutes in local time).
String formatChatBubbleTime(String localeName, DateTime at) {
  return DateFormat.Hm(localeName).format(at.toLocal());
}
