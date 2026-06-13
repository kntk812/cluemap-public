import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/widget_post.dart';
import 'package:cluemap/features/post/widget_text_post.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:flutter/material.dart';

class PlaceSheetPostsSliver extends StatelessWidget {
  const PlaceSheetPostsSliver({
    super.key,
    required this.posts,
    required this.isInitialLoading,
    required this.isLoadingMore,
  });

  final List<Post> posts;
  final bool isInitialLoading;
  final bool isLoadingMore;

  Widget _buildPostListItem(int index) {
    // 最後にローディング表示
    if (index >= posts.length) {
      return const Padding(
        padding: EdgeInsets.only(top: 16, bottom: 24),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 3,
            ),
          ),
        ),
      );
    }

    final post = posts[index];
    if (post.postType == 'image' && post.images.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: WidgetPost(post: post),
      );
    }

    return WidgetTextPost(post: post);
  }

  Widget _buildSkeletonCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AspectRatio(
        aspectRatio: 1 / 1.3,
        child: Container(
          decoration: BoxDecoration(
            color: lightGray,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isInitialLoading) {
      return SliverList(
        delegate: SliverChildListDelegate(
          List.generate(3, (_) => _buildSkeletonCard()),
        ),
      );
    }
    if (posts.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            'まだ投稿がありません',
            style: const TextStyle(color: gray),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => _buildPostListItem(index),
        childCount: posts.length + (isLoadingMore ? 1 : 0),
      ),
    );
  }
}
