import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/post_author_display.dart';
import 'package:cluemap/features/post/post_author_profile_nav.dart';
import 'package:cluemap/features/post/post_card_avatar.dart';
import 'package:cluemap/shared/image/app_image.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class WidgetPost extends StatefulWidget {
  final Post post;
  const WidgetPost({super.key, required this.post});

  @override
  State<WidgetPost> createState() => _WidgetPostState();
}

class _WidgetPostState extends State<WidgetPost> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.post.images;
    if (images.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context),
        AspectRatio(
          aspectRatio: 1 / 1.3,
          child: Stack(
            children: [
              Positioned.fill(
                child: IndexedStack(
                  index: _currentIndex,
                  sizing: StackFit.expand,
                  children: [
                    for (final img in images)
                      KeyedSubtree(
                        key: ValueKey<String>(_imageFileKey(img)),
                        child: _buildImage(img),
                      ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Row(
                  children: [
                    _buildTapArea(onTap: () {
                      if (_currentIndex > 0) {
                        setState(() => _currentIndex--);
                      }
                    }),
                    _buildTapArea(onTap: () {
                      if (_currentIndex < images.length - 1) {
                        setState(() => _currentIndex++);
                      }
                    }),
                  ],
                ),
              ),
              if (images.length > 1)
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _buildIndicators(images.length),
                  ),
                ),
            ],
          ),
        ),
        _buildFooter(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final formattedDate = DateFormat('d MMMM, yy').format(widget.post.postAt);
    final authorLabel = postAuthorDisplayLabel(widget.post, l10n);
    final authorTappable = postAuthorProfileNavigable(widget.post);

    final authorStyle = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );

    final metaStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: postAuthorProfileTooltipWrap(
              enabled: authorTappable,
              message: l10n.post_author_openProfile,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: authorTappable
                      ? () => pushPostAuthorProfile(context, widget.post)
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        PostCardAvatar(
                          iconPath: widget.post.authorIconPath,
                          diameter: 32,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            authorLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: authorStyle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            formattedDate,
            style: metaStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final hasContent = widget.post.content.trim().isNotEmpty;
    final hasTags = widget.post.tags.isNotEmpty;

    if (!hasContent && !hasTags) {
      return const SizedBox(height: 12); // Minimum bottom spacing
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasContent) _buildContentPreview(context),
          if (hasTags) ...[
            if (hasContent) const SizedBox(height: 12),
            _buildTags(context),
          ],
        ],
      ),
    );
  }

  Widget _buildTags(BuildContext context) {
    final theme = Theme.of(context);
    final tagStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: widget.post.tags
          .map((tag) => Text(
                '#$tag',
                style: tagStyle,
              ))
          .toList(),
    );
  }

  Widget _buildTapArea({required VoidCallback onTap}) {
    return Expanded(
        child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox.expand()));
  }

  Widget _buildIndicators(int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Container(
            width: i == _currentIndex ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == _currentIndex
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 2,
                  offset: Offset(0, 1),
                )
              ],
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildImage(MultiImageFile image) {
    return ImageFromMultiImageFile(
      image: image,
      fit: BoxFit.cover,
      placeholder: Container(color: Colors.grey.shade100),
      errorWidget: const Center(child: Icon(Icons.error, color: Colors.grey)),
    );
  }

  Widget _buildContentPreview(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface,
      height: 1.5,
    );
    final suffixStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.5,
    );
    const suffix = '...もっと見る';
    const maxLines = 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = widget.post.content.trim();
        final maxWidth = constraints.maxWidth;
        final textDirection = Directionality.of(context);

        final measure = TextPainter(
          text: TextSpan(text: content, style: baseStyle),
          maxLines: maxLines,
          textDirection: textDirection,
        )..layout(maxWidth: maxWidth);

        final isOverflowing = measure.didExceedMaxLines;
        if (!isOverflowing) {
          return Text(
            content,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: baseStyle,
          );
        }

        int low = 0;
        int high = content.length;
        while (low <= high) {
          final mid = low + (high - low) ~/ 2;
          final truncated = content.substring(0, mid);
          final testMeasure = TextPainter(
            text: TextSpan(
              style: baseStyle,
              children: [
                TextSpan(text: truncated),
                TextSpan(text: suffix, style: suffixStyle),
              ],
            ),
            maxLines: maxLines,
            textDirection: textDirection,
          )..layout(maxWidth: maxWidth);

          if (testMeasure.didExceedMaxLines) {
            high = mid - 1;
          } else {
            low = mid + 1;
          }
        }

        final safeLength = high.clamp(0, content.length).toInt();
        final truncatedContent = content.substring(0, safeLength);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showContentModal,
          child: RichText(
            text: TextSpan(
              style: baseStyle,
              children: [
                TextSpan(text: truncatedContent),
                TextSpan(text: suffix, style: suffixStyle),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showContentModal() {
    final theme = Theme.of(context);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      showDragHandle: true,
      barrierColor: Colors.black.withValues(alpha: 0.2),
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final screenHeight = MediaQuery.sizeOf(context).height;
        final minHeight = screenHeight * 0.2;
        final maxHeight = screenHeight * 0.45;
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minHeight,
              maxHeight: maxHeight,
              minWidth: double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: double.infinity,
                  child: SelectableText(
                    widget.post.content,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _imageFileKey(MultiImageFile img) {
    if (img.id.isNotEmpty) {
      return img.id;
    }
    if (img.supabasePath.isNotEmpty) {
      return img.supabasePath;
    }
    if (img.path.isNotEmpty) {
      return img.path;
    }
    return 'empty_${identityHashCode(img)}';
  }
}