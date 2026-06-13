import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/post_author_display.dart';
import 'package:cluemap/features/post/post_author_profile_nav.dart';
import 'package:cluemap/features/post/post_card_avatar.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Text post card: low-saturation minimal editorial layout (theme-driven).
class WidgetTextPost extends StatefulWidget {
  final Post post;

  const WidgetTextPost({
    super.key,
    required this.post,
  });

  @override
  State<WidgetTextPost> createState() => _WidgetTextPostState();
}

class _WidgetTextPostState extends State<WidgetTextPost> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final formattedDate = DateFormat('d MMMM, yy').format(widget.post.postAt);
    final authorLabel = postAuthorDisplayLabel(widget.post, l10n);
    final authorTappable = postAuthorProfileNavigable(widget.post);

    final bodyStyle = textTheme.bodyLarge?.copyWith(
      fontSize: 15.5,
      height: 1.6,
      letterSpacing: 0.1,
      color: cs.onSurface,
      fontWeight: FontWeight.w400,
    );

    final metaStyle = textTheme.bodySmall?.copyWith(
      color: cs.onSurfaceVariant.withValues(alpha: 0.85),
      letterSpacing: 0.15,
      fontWeight: FontWeight.w400,
    );

    final authorStyle = textTheme.labelLarge?.copyWith(
      color: cs.onSurface.withValues(alpha: 0.92),
      fontWeight: FontWeight.w600,
      letterSpacing: 0.02,
    );

    final tagStyle = textTheme.bodySmall?.copyWith(
      color: cs.onSurfaceVariant.withValues(alpha: 0.9),
      letterSpacing: 0.35,
      fontWeight: FontWeight.w500,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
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
          if (widget.post.content.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildContentPreview(context, bodyStyle),
          ],
          if (widget.post.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: widget.post.tags
                  .map(
                    (tag) => Text(
                      '#$tag',
                      style: tagStyle,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContentPreview(BuildContext context, TextStyle? baseStyle) {
    final theme = Theme.of(context);
    final fallbackStyle = baseStyle ?? const TextStyle();
    final suffixStyle = fallbackStyle.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    const suffix = '...もっと見る';
    const maxLines = 6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = widget.post.content.trim();
        final maxWidth = constraints.maxWidth;
        final textDirection = Directionality.of(context);

        final measure = TextPainter(
          text: TextSpan(text: content, style: fallbackStyle),
          maxLines: maxLines,
          textDirection: textDirection,
        )..layout(maxWidth: maxWidth);

        final isOverflowing = measure.didExceedMaxLines;
        if (!isOverflowing) {
          return Text(
            content,
            style: fallbackStyle,
          );
        }

        int low = 0;
        int high = content.length;
        while (low <= high) {
          final mid = low + (high - low) ~/ 2;
          final truncated = content.substring(0, mid);
          final testMeasure = TextPainter(
            text: TextSpan(
              style: fallbackStyle,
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
              style: fallbackStyle,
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
        final maxHeight = screenHeight * 0.8;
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
}
