import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/post_local_date_grouping.dart';

/// Groups [posts] by local calendar date, and sorts the posts within each day
/// by `postAt` ascending (chronological order) for the calendar timeline.
List<PostLocalDateGroup> calendarDayGroupsFromPosts(List<Post> posts) {
  if (posts.isEmpty) return [];

  final initialGroups = groupPostsByLocalCalendarDate(posts);

  return initialGroups.map((group) {
    final sortedPosts = group.posts.toList()
      ..sort((a, b) => a.postAt.compareTo(b.postAt));
    return PostLocalDateGroup(
      localDay: group.localDay,
      posts: sortedPosts,
    );
  }).toList();
}
