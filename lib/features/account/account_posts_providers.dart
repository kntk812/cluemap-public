import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/posts_repository.dart';

/// List (full-width squares) vs grid (~3 columns) for the account posts tab.
enum AccountPostsLayoutMode {
  list,
  grid,
}

/// Layout toggle per [userId] so different profile routes keep independent state.
final accountPostsLayoutModeProvider =
    StateProvider.family<AccountPostsLayoutMode, String>(
  (ref, userId) => AccountPostsLayoutMode.list,
);

/// Photo posts for a profile, newest first (repository omits text-only posts).
final accountUserPostsWithImagesProvider =
    FutureProvider.family<List<Post>, String>((ref, userId) async {
  if (userId.isEmpty) return [];
  return postsRepository.loadPostsWithImagesForUser(userId);
});
