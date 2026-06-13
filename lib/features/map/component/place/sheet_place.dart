import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/features/map/component/place/sheet_place_components/sheet_place_footer.dart';
import 'package:cluemap/features/map/component/place/sheet_place_components/sheet_place_header.dart';
import 'package:cluemap/features/map/component/place/sheet_place_components/sheet_place_posts_sliver.dart';
import 'package:cluemap/features/home/modal/home_sheet_coordinator.dart';
import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/place_posts_provider.dart';
import 'package:cluemap/features/post/posts_repository.dart';
import 'package:cluemap/shared/image/image_precache.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/page_router.dart';

// -----------------------------------------------------------------------------
// タップされた場所についてのシート
// -----------------------------------------------------------------------------

/// 場所の詳細情報を表示するシート
class PlaceSheet extends ConsumerStatefulWidget {
  final ScrollController? scrollController;
  final DraggableScrollableController? dragController;

  /// In [HomeSheetStackOverlay], only the top layer is `true` so the
  /// [scrollController] is attached to the active sheet.
  final bool isStackActive;

  final MapPlace? mapPlace;

  const PlaceSheet({
    super.key,
    this.scrollController,
    this.dragController,
    required this.isStackActive,
    this.mapPlace,
  });

  @override
  ConsumerState<PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends ConsumerState<PlaceSheet> {
  List<Post> _posts = [];
  bool _isInitialLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;

  /// 次に「前月」を取りに行くためのカーソル（今いちばん古い月）
  ///
  /// `place_monthly_posts.year_month` は UTC で `YYYYMM` 形式（例: 202603）
  int? _oldestLoadedYearMonth;

  // current sheet height (0.0 ~ 1.0)
  double currentHeight = 1.0;

  @override
  void initState() {
    super.initState();
    _setupDragControllerListener();
  }

  void _setupDragControllerListener() {
    widget.dragController?.addListener(() {
      final newSize = widget.dragController!.size;
      if (currentHeight != newSize && mounted) {
        setState(() => currentHeight = newSize);
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PlaceSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isStackActive && !widget.isStackActive) {
      FocusScope.of(context).unfocus();
    }
    final oldId = oldWidget.mapPlace?.id;
    final newId = widget.mapPlace?.id;
    if (oldId != newId) {
      setState(() {
        _posts = [];
        _isInitialLoading = true;
        _isLoadingMore = false;
        _hasMore = false;
        _oldestLoadedYearMonth = null;
      });
    }
  }

  Future<void> _loadPreviousMonthIfNeeded() async {
    if (!mounted) return;
    if (_isInitialLoading || _isLoadingMore) return;
    if (!_hasMore) return;
    if (_oldestLoadedYearMonth == null) return;

    final place = widget.mapPlace;
    if (place == null || place.id.isEmpty) return;

    setState(() => _isLoadingMore = true);

    try {
      final page = await postsRepository.loadPreviousPostsByPlaceMonthly(
        place.id,
        cursorYearMonth: _oldestLoadedYearMonth!,
      );

      if (!mounted) return;
      setState(() {
        _posts = [..._posts, ...page.posts];
        _oldestLoadedYearMonth = page.yearMonth;
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasMore = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _openRouteSheet() async {
    final place = widget.mapPlace;
    if (place == null) return;

    await ref.read(homeSheetCoordinatorProvider).openRouteForDestination(
          context,
          ref,
          place,
        );
  }

  bool _onScrollNotification(
    ScrollNotification notification, {
    required bool canLoadMore,
  }) {
    if (!canLoadMore) return false;
    if (notification is ScrollUpdateNotification) {
      final metrics = notification.metrics;
      final remaining = metrics.maxScrollExtent - metrics.pixels;
      if (remaining <= 200) {
        unawaited(_loadPreviousMonthIfNeeded());
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mapPlace = widget.mapPlace;
    final placeId = mapPlace?.id ?? '';

    ref.listen(placePostsProvider(placeId), (prev, next) {
      next.when(
        data: (page) {
          if (mounted) {
            setState(() {
              _posts = page.posts;
              _oldestLoadedYearMonth = page.yearMonth;
              _hasMore = page.hasMore;
              _isInitialLoading = false;
            });
            // 表示前に最初の数件の画像をプリフェッチ（体感を改善）
            final images = page.posts
                .take(3)
                .expand((p) => p.images)
                .where((i) => i.supabasePath.trim().isNotEmpty)
                .toList();
            if (images.isNotEmpty) {
              unawaited(precachePostImages(context, images));
            }
          }
        },
        loading: () {
          if (mounted) {
            setState(() {
              _posts = [];
              _isInitialLoading = true;
              _hasMore = false;
              _oldestLoadedYearMonth = null;
            });
          }
        },
        error: (_, __) {
          if (mounted) {
            setState(() {
              _posts = [];
              _isInitialLoading = false;
              _hasMore = false;
              _oldestLoadedYearMonth = null;
            });
          }
        },
      );
    });

    // Sync if provider already has cached data (e.g. when reopening same place:
    // new PlaceSheet mounts while old one hasn't disposed yet, so provider keeps data
    // but ref.listen doesn't fire since the value didn't change)
    if (placeId.isNotEmpty) {
      final cached = ref.read(placePostsProvider(placeId));
      cached.when(
        data: (page) {
          if (_posts.isEmpty && page.posts.isNotEmpty && mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _posts = page.posts;
                  _oldestLoadedYearMonth = page.yearMonth;
                  _hasMore = page.hasMore;
                  _isInitialLoading = false;
                });
                final images = page.posts
                    .take(3)
                    .expand((p) => p.images)
                    .where((i) => i.supabasePath.trim().isNotEmpty)
                    .toList();
                if (images.isNotEmpty) {
                  unawaited(precachePostImages(context, images));
                }
              }
            });
          }
        },
        loading: () {
          if (_posts.isEmpty && !_isInitialLoading && mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _isInitialLoading = true;
                  _hasMore = false;
                  _oldestLoadedYearMonth = null;
                });
              }
            });
          }
        },
        error: (_, __) => null,
      );
    }

    final name = mapPlace?.name ?? l10n.location_custom;
    final category = mapPlace?.category ?? l10n.location_category;

    final isFooterVisible = currentHeight > 0.35;

    return Stack(
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) => _onScrollNotification(
              notification,
              canLoadMore: widget.isStackActive,
            ),
            child: CustomScrollView(
              controller: widget.scrollController,
              cacheExtent: 800,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: 80.0,
                    bottom: isFooterVisible ? 84.0 : 20.0,
                  ),
                  sliver: PlaceSheetPostsSliver(
                    posts: _posts,
                    isInitialLoading: _isInitialLoading,
                    isLoadingMore: _isLoadingMore,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            color: Theme.of(context).colorScheme.surface,
            child: PlaceSheetHeader(
              ref: ref,
              name: name,
              category: category,
            ),
          ),
        ),
        AnimatedSlide(
          offset: isFooterVisible ? Offset.zero : const Offset(0, 1.2),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Theme.of(context).colorScheme.surface,
              child: PlaceSheetFooter(
                l10n: l10n,
                onRoutePressed: mapPlace != null
                    ? () => unawaited(_openRouteSheet())
                    : null,
                onPostPressed: () async {
                  if (mapPlace != null) {
                    await context.push(
                      AppRoutes.createPost,
                      extra: [mapPlace.id],
                    );
                  } else {
                    await context.push(AppRoutes.createPost);
                  }

                  if (!mounted) return;
                  if (mapPlace != null && mapPlace.id.isNotEmpty) {
                    ref.invalidate(placePostsProvider(mapPlace.id));
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
