import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:cluemap/features/account/account_posts_providers.dart';
import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/posts_repository.dart';
import 'package:cluemap/features/post/post_local_date_grouping.dart';
import 'package:cluemap/shared/image/app_image.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Posts tab: date sections, list or ~3-column grid of square thumbnails, empty state.
class AccountPostsTab extends ConsumerWidget {
  const AccountPostsTab({
    super.key,
    required this.userId,
    this.isOwnProfile = false,
  });

  final String userId;
  final bool isOwnProfile;

  Future<void> _onDeletePost(BuildContext context, WidgetRef ref, Post post) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.post_delete_confirm_title),
        content: Text(l10n.post_delete_confirm_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.account_cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: Text(l10n.post_delete_confirm_action),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await postsRepository.deletePost(postId: post.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.post_delete_success)),
        );
      }
      ref.invalidate(accountUserPostsWithImagesProvider(userId));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.post_delete_error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final postsAsync = ref.watch(accountUserPostsWithImagesProvider(userId));
    final layoutMode = ref.watch(accountPostsLayoutModeProvider(userId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.account_posts_showAsList,
                  isSelected: layoutMode == AccountPostsLayoutMode.list,
                  onPressed: () {
                    ref
                        .read(accountPostsLayoutModeProvider(userId).notifier)
                        .state = AccountPostsLayoutMode.list;
                  },
                  icon: const Icon(Symbols.view_list_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: layoutMode == AccountPostsLayoutMode.list
                        ? colorScheme.onSecondaryContainer
                        : colorScheme.onSurfaceVariant,
                    backgroundColor: layoutMode == AccountPostsLayoutMode.list
                        ? colorScheme.secondaryContainer
                        : null,
                  ),
                ),
                IconButton(
                  tooltip: l10n.account_posts_showAsGrid,
                  isSelected: layoutMode == AccountPostsLayoutMode.grid,
                  onPressed: () {
                    ref
                        .read(accountPostsLayoutModeProvider(userId).notifier)
                        .state = AccountPostsLayoutMode.grid;
                  },
                  icon: const Icon(Symbols.grid_view_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: layoutMode == AccountPostsLayoutMode.grid
                        ? colorScheme.onSecondaryContainer
                        : colorScheme.onSurfaceVariant,
                    backgroundColor: layoutMode == AccountPostsLayoutMode.grid
                        ? colorScheme.secondaryContainer
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: postsAsync.when(
            data: (posts) {
              if (posts.isEmpty) {
                return _AccountPostsEmpty(
                  title: l10n.account_posts_emptyTitle,
                  body: l10n.account_posts_emptyBody,
                );
              }
              final groups = groupPostsByLocalCalendarDate(posts);
              final localeName = Localizations.localeOf(context).toString();
              return CustomScrollView(
                slivers: [
                  for (final group in groups) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          DateFormat.yMMMd(localeName).format(group.localDay),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    if (layoutMode == AccountPostsLayoutMode.list)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final post = group.posts[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _AccountPostSquareThumb(
                                  post: post,
                                  onLongPress: isOwnProfile
                                      ? () => _onDeletePost(context, ref, post)
                                      : null,
                                ),
                              );
                            },
                            childCount: group.posts.length,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                            childAspectRatio: 1,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _AccountPostSquareThumb(
                                post: group.posts[index],
                                onLongPress: isOwnProfile
                                    ? () => _onDeletePost(context, ref, group.posts[index])
                                    : null,
                              );
                            },
                            childCount: group.posts.length,
                          ),
                        ),
                      ),
                  ],
                ],
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  error.toString(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountPostSquareThumb extends StatelessWidget {
  const _AccountPostSquareThumb({
    required this.post,
    this.onLongPress,
  });

  final Post post;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final image = post.images.isNotEmpty ? post.images.first : null;

    final placeholder = Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: colorScheme.primary,
        ),
      ),
    );

    final errorWidget = Center(
      child: Icon(
        Symbols.broken_image_rounded,
        color: colorScheme.onSurfaceVariant,
      ),
    );

    Widget child;
    if (image == null) {
      child = ColoredBox(
        color: colorScheme.surfaceContainerHighest,
        child: errorWidget,
      );
    } else {
      child = ImageFromMultiImageFile(
        image: image,
        fit: BoxFit.cover,
        placeholder: placeholder,
        errorWidget: errorWidget,
      );
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(
          aspectRatio: 1,
          child: child,
        ),
      ),
    );
  }
}

class _AccountPostsEmpty extends StatelessWidget {
  const _AccountPostsEmpty({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Symbols.photo_library_rounded,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
