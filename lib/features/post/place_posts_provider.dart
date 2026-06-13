import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/post/posts_repository.dart';

/// 場所ごとの最新月次投稿ページを取得する FutureProvider。
///
/// [FutureProvider.autoDispose] では [ref.read(placePostsProvider(id).future)] だけの
/// プリフェッチではリスナーがなく、取得中に破棄→シート表示で **同じ取得が二重** に
/// 走ることがあるため、通常の [FutureProvider.family] にしている。
/// （不要になったら [ref.invalidate] で破棄）
final placePostsProvider =
    FutureProvider.family<MonthlyPostsPage, String>((ref, placeId) async {
  if (placeId.isEmpty) {
    return const MonthlyPostsPage(yearMonth: null, posts: [], hasMore: false);
  }
  try {
    return await postsRepository.loadLatestPostsByPlaceMonthly(placeId);
  } catch (e) {
    final posts = await postsRepository.loadPostsByPlace(placeId);
    return MonthlyPostsPage(yearMonth: null, posts: posts, hasMore: false);
  }
});
