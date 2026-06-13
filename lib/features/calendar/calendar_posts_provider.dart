import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/posts_repository.dart';

final calendarUserPostsProvider =
    FutureProvider.family<List<Post>, String>((ref, userId) async {
  if (userId.isEmpty) return [];
  return postsRepository.loadPostsForCalendar(userId);
});
