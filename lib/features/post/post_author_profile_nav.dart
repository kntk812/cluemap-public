import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/shared/page_router.dart';

bool postAuthorProfileNavigable(Post post) => post.userId.trim().isNotEmpty;

void pushPostAuthorProfile(BuildContext context, Post post) {
  final id = post.userId.trim();
  if (id.isEmpty) return;
  context.push(AppRoutes.profileLocation(id));
}

/// Long-press hint when the author row opens a profile.
Widget postAuthorProfileTooltipWrap({
  required bool enabled,
  required String message,
  required Widget child,
}) {
  if (!enabled) return child;
  return Tooltip(message: message, child: child);
}
