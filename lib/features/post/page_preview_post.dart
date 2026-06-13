import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:cluemap/features/account/user/profile.dart';
import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/posts_repository.dart';
import 'package:cluemap/features/post/widget_post.dart';
import 'package:cluemap/features/post/widget_text_post.dart';
import 'package:cluemap/shared/theme/light_theme.dart';

class PagePreviewPost extends ConsumerStatefulWidget {
  final Post post;
  const PagePreviewPost({super.key, required this.post});

  @override
  ConsumerState<PagePreviewPost> createState() => _PagePreviewPostState();
}

class _PagePreviewPostState extends ConsumerState<PagePreviewPost> {
  bool _isPosting = false;

  Post _displayPost(Profile? profile) {
    if (profile == null) return widget.post;
    final id = profile.id.trim();
    return widget.post.copyWith(
      userId: id.isNotEmpty ? id : widget.post.userId,
      authorName: profile.name,
      authorHandle: profile.handle,
      authorIconPath: profile.icon,
    );
  }

  Future<void> _submit() async {
    if (_isPosting) return;

    // テキストも画像も空なら投稿しない
    final hasText = widget.post.content.trim().isNotEmpty;
    final hasImages = widget.post.images.isNotEmpty;
    if (!hasText && !hasImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('テキストか画像のどちらかは必要です。')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      await postsRepository.createPost(widget.post);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('投稿しました。')),
      );

      // プレビューと作成画面を閉じてホームに戻る
      Navigator.of(context)
        ..pop()
        ..pop();
    } on PostsRepositoryAuthException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ログインが必要です。')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('投稿に失敗しました: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final displayPost = _displayPost(profile);

    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        title: const Text(
          'Preview',
          style: TextStyle(
            color: black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Symbols.arrow_back, color: black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: displayPost.postType == 'image'
                    ? WidgetPost(post: displayPost)
                    : WidgetTextPost(post: displayPost),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isPosting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5DC1B9),
                      foregroundColor: white,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: Text(
                      _isPosting ? 'POSTING...' : 'POST',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
