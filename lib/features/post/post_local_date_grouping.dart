import 'package:cluemap/features/post/class_post.dart';

/// One section for profile / feed UIs: all [posts] share the same local calendar day.
///
/// [localDay] is midnight in the local timezone for that calendar date
/// (`DateTime(y, m, d)`), suitable for formatting as a section header.
class PostLocalDateGroup {
  const PostLocalDateGroup({
    required this.localDay,
    required this.posts,
  });

  final DateTime localDay;
  final List<Post> posts;
}

/// Returns the local calendar date for [instant] as local midnight.
DateTime localCalendarDayFromInstant(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Groups [posts] by [Post.postAt] in the **local** timezone, preserving input order.
///
/// Assumes [posts] is already sorted (e.g. `post_at` descending); each group's
/// [PostLocalDateGroup.posts] keeps that order. Adjacent posts on the same local
/// day appear in the same group.
List<PostLocalDateGroup> groupPostsByLocalCalendarDate(List<Post> posts) {
  if (posts.isEmpty) {
    return const [];
  }

  final groups = <PostLocalDateGroup>[];
  DateTime? currentDay;
  var bucket = <Post>[];

  void flush() {
    final day = currentDay;
    if (day != null && bucket.isNotEmpty) {
      groups.add(
        PostLocalDateGroup(
          localDay: day,
          posts: List<Post>.unmodifiable(bucket),
        ),
      );
    }
  }

  for (final post in posts) {
    final day = localCalendarDayFromInstant(post.postAt);
    if (currentDay == null || day != currentDay) {
      flush();
      currentDay = day;
      bucket = <Post>[post];
    } else {
      bucket.add(post);
    }
  }
  flush();

  return List<PostLocalDateGroup>.unmodifiable(groups);
}
