import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/post/class_post.dart';

import 'repository/posts_repository_calendar_impl.dart';
import 'repository/posts_repository_create_impl.dart';
import 'repository/posts_repository_delete_impl.dart';
import 'repository/posts_repository_legacy_impl.dart';
import 'repository/posts_repository_monthly_impl.dart';
import 'repository/posts_repository_models.dart';
import 'repository/posts_repository_update_impl.dart';
import 'repository/posts_repository_user_feed_impl.dart';

export 'repository/posts_repository_models.dart';

/// Supabase の `posts` / `post_places` / `post_images` へのアクセスを集約する。
class PostsRepository {
  PostsRepository(this._client);

  final SupabaseClient _client;

  /// プレビュー画面で作成される投稿を保存する（DB insert + Storage upload + post_images insert）。
  ///
  /// 既存の UI のロジックを移植しているため、処理内容はこれまでと同等です。
  Future<void> createPost(Post post) async {
    await createPostImpl(client: _client, post: post);
  }

  /// Update `posts.rated_star` (and `updated_at`) so SQL triggers can update
  /// `place_monthly_posts` / `place_infos`.
  ///
  /// IMPORTANT:
  /// Aggregation triggers are defined for `after update on public.posts
  /// when (OLD.rated_star is distinct from NEW.rated_star)`.
  /// Therefore, rated-star editing must update the `posts` table directly.
  Future<void> updatePostRatedStar({
    required String postId,
    required double? ratedStar,
  }) async {
    await updatePostRatedStarImpl(
      client: _client,
      postId: postId,
      ratedStar: ratedStar,
    );
  }

  Future<MonthlyPostsPage> loadLatestPostsByPlaceMonthly(
    String placeId,
  ) async {
    return loadLatestPostsByPlaceMonthlyImpl(
      client: _client,
      placeId: placeId,
    );
  }

  /// Load one month page older than [cursorYearMonth] (exclusive).
  ///
  /// `cursorYearMonth` must be in the same format as
  /// `place_monthly_posts.year_month` (UTC `YYYYMM`, e.g. 202603).
  Future<MonthlyPostsPage> loadPreviousPostsByPlaceMonthly(
    String placeId, {
    required int cursorYearMonth,
  }) async {
    return loadPreviousPostsByPlaceMonthlyImpl(
      client: _client,
      placeId: placeId,
      cursorYearMonth: cursorYearMonth,
    );
  }

  /// Legacy entry point for the current UI.
  ///
  /// Now it loads the latest month via `place_monthly_posts` and assembles
  /// `Post`/`MultiImageFile` from `post_ids`.
  ///
  /// If the monthly tables are not available yet, it falls back to the
  /// original `post_places`-join implementation.
  Future<List<Post>> loadPostsByPlace(String placeId) async {
    try {
      final page = await loadLatestPostsByPlaceMonthly(placeId);
      return page.posts;
    } on PostgrestException {
      // Monthly aggregation tables may not exist in early migrations.
      return loadPostsByPlaceLegacyImpl(
        client: _client,
        placeId: placeId,
      );
    }
  }

  /// Profile feed: posts for [userId] with `post_at` descending, assembled with
  /// batched `post_images` rows (same pattern as legacy / monthly loaders).
  ///
  /// Excludes posts with no usable images (empty `path` rows are ignored).
  Future<List<Post>> loadPostsWithImagesForUser(String userId) {
    return loadPostsWithImagesForUserImpl(
      client: _client,
      userId: userId,
    );
  }

  /// Calendar feed: posts for [userId] with `post_at` descending, assembled with
  /// batched `post_images` rows.
  ///
  /// Returns all post types, including posts without images.
  Future<List<Post>> loadPostsForCalendar(String userId) {
    return loadPostsForCalendarImpl(
      client: _client,
      userId: userId,
    );
  }

  /// Edge Function `delete-post` を呼び出して投稿を削除する。
  Future<void> deletePost({required String postId}) async {
    await deletePostImpl(
      client: _client,
      postId: postId,
    );
  }
}

final postsRepository = PostsRepository(Supabase.instance.client);

