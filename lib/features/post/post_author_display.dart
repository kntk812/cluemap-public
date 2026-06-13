import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Primary label for post cards (name, @handle, short id, or localized fallback).
String postAuthorDisplayLabel(Post post, AppLocalizations l10n) {
  final name = post.authorName?.trim();
  if (name != null && name.isNotEmpty) return name;
  final handle = post.authorHandle?.trim();
  if (handle != null && handle.isNotEmpty) return '@$handle';
  final id = post.userId.trim();
  if (id.length >= 8) return id.substring(0, 8);
  if (id.isNotEmpty) return id;
  return l10n.post_card_authorUnknown;
}
