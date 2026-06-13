import 'package:cluemap/features/post/class_post.dart';

class PostsRepositoryAuthException implements Exception {
  final String message;
  PostsRepositoryAuthException(this.message);

  @override
  String toString() => message;
}

/// A single month "page" of posts for a place.
class MonthlyPostsPage {
  const MonthlyPostsPage({
    required this.yearMonth,
    required this.posts,
    required this.hasMore,
  });

  final int? yearMonth;
  final List<Post> posts;
  final bool hasMore;
}

