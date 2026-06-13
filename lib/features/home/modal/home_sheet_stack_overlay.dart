import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/agent/sheet_agent_chat.dart';
import 'package:cluemap/features/home/modal/home_modal_state.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/features/map/component/place/sheet_place.dart';
import 'package:cluemap/features/map/component/route/sheet_route.dart';
import 'package:cluemap/features/map/component/route/route_sheet_args.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

/// [DraggableScrollableController.animateTo] and [AnimatedContainer] use the
/// same duration/curve so padding and sheet motion stay aligned.
const Duration _kSheetMotionDuration = Duration(milliseconds: 400);
const Cubic _kSheetMotionCurve = Curves.easeInOutCubic;

/// Renders [sheetStackProvider] as stacked [DraggableScrollableSheet]s.
/// No full-screen barrier; the map stays interactive outside sheet hit areas.
class HomeSheetStackOverlay extends ConsumerStatefulWidget {
  const HomeSheetStackOverlay({super.key});

  @override
  ConsumerState<HomeSheetStackOverlay> createState() =>
      _HomeSheetStackOverlayState();
}

class _HomeSheetStackOverlayState extends ConsumerState<HomeSheetStackOverlay> {
  static const double _minChildSize = 0.2;
  static const double _maxChildSize = 1.0;

  final List<ModalLayer> _exitingLayers = [];

  void _onExitComplete(ModalLayer layer) {
    if (!mounted) return;
    setState(() {
      _exitingLayers.removeWhere((e) => e.id == layer.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeLayers = ref.watch(sheetStackProvider);

    ref.listen<List<ModalLayer>>(sheetStackProvider, (previous, next) {
      final oldList = previous ?? [];
      final newIds = next.map((e) => e.id).toSet();
      bool needsRebuild = false;

      for (final oldLayer in oldList) {
        if (!newIds.contains(oldLayer.id) &&
            !_exitingLayers.any((e) => e.id == oldLayer.id)) {
          _exitingLayers.add(oldLayer);
          needsRebuild = true;
        }
      }

      if (needsRebuild && mounted) {
        setState(() {});
      }
    });

    final allItems = [...activeLayers, ..._exitingLayers]..sort((a, b) {
        final aIndex = int.tryParse(a.id.split('_').last) ?? 0;
        final bIndex = int.tryParse(b.id.split('_').last) ?? 0;
        return aIndex.compareTo(bIndex);
      });

    if (allItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        for (final layer in allItems)
          Positioned.fill(
            child: _SheetStackLayer(
              key: ValueKey<String>(layer.id),
              layer: layer,
              isActive:
                  activeLayers.isNotEmpty && activeLayers.last.id == layer.id,
              isExiting: _exitingLayers.any((e) => e.id == layer.id),
              minChildSize: _minChildSize,
              maxChildSize: _maxChildSize,
              onExitComplete: () => _onExitComplete(layer),
            ),
          ),
      ],
    );
  }
}

class _SheetStackLayer extends ConsumerStatefulWidget {
  const _SheetStackLayer({
    super.key,
    required this.layer,
    required this.isActive,
    required this.isExiting,
    required this.minChildSize,
    required this.maxChildSize,
    required this.onExitComplete,
  });

  final ModalLayer layer;
  final bool isActive;
  final bool isExiting;
  final double minChildSize;
  final double maxChildSize;
  final VoidCallback onExitComplete;

  @override
  ConsumerState<_SheetStackLayer> createState() => _SheetStackLayerState();
}

class _SheetStackLayerState extends ConsumerState<_SheetStackLayer>
    with SingleTickerProviderStateMixin {
  late final DraggableScrollableController _controller;
  late final AnimationController _enterController;
  late final Animation<Offset> _enterAnimation;

  double _currentHeight = 0.5;
  bool _hasStartedExit = false;

  @override
  void initState() {
    super.initState();
    _currentHeight =
        widget.layer.savedSize.clamp(widget.minChildSize, widget.maxChildSize);
    _controller = DraggableScrollableController();
    _controller.addListener(_onDraggableExtentChanged);

    _enterController = AnimationController(
      vsync: this,
      duration: _kSheetMotionDuration,
    );
    _enterAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _enterController,
      curve: _kSheetMotionCurve,
    ));

    // Start enter animation
    _enterController.forward();
  }

  void _onDraggableExtentChanged() {
    if (!_controller.isAttached) return;

    final newSize = _controller.size;
    if (_currentHeight != newSize) {
      setState(() {
        _currentHeight = newSize;
      });
    }

    if (!widget.isActive) return;
    ref.read(sheetStackProvider.notifier).reportTopExtent(newSize);
  }

  @override
  void dispose() {
    _enterController.dispose();
    _controller.removeListener(_onDraggableExtentChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _SheetStackLayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isExiting && !_hasStartedExit) {
      _hasStartedExit = true;
      _enterController.reverse().then((_) {
        widget.onExitComplete();
      });
    } else if (!widget.isExiting && oldWidget.isActive != widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _applyActiveState();
      });
    }
  }

  void _applyActiveState() {
    if (!_controller.isAttached) return;
    if (widget.isActive) {
      final target = widget.layer.savedSize.clamp(
        widget.minChildSize,
        widget.maxChildSize,
      );
      if ((currentExtent - target).abs() < 0.001) return;
      _controller.animateTo(
        target,
        duration: _kSheetMotionDuration,
        curve: _kSheetMotionCurve,
      );
    } else {
      if ((currentExtent - widget.minChildSize).abs() < 0.001) return;
      _controller.animateTo(
        widget.minChildSize,
        duration: _kSheetMotionDuration,
        curve: _kSheetMotionCurve,
      );
    }
  }

  /// Current sheet extent when controller is attached (used for skip checks).
  double get currentExtent => _controller.isAttached
      ? _controller.size
      : widget.layer.savedSize.clamp(
          widget.minChildSize,
          widget.maxChildSize,
        );

  double get _initialSize =>
      widget.layer.savedSize.clamp(widget.minChildSize, widget.maxChildSize);

  Widget _buildSheetBody(ScrollController scrollController) {
    final args = widget.layer.args;
    switch (widget.layer.kind) {
      case HomeSheetKind.agent:
        return AgentSheet(
          scrollController: scrollController,
          dragController: _controller,
          isStackActive: widget.isActive,
          initialChatId: _agentChatIdFromArgs(args),
          initialImageFiles: _agentImagesFromArgs(args),
        );
      case HomeSheetKind.place:
        return PlaceSheet(
          scrollController: scrollController,
          dragController: _controller,
          isStackActive: widget.isActive,
          mapPlace: args is MapPlace ? args : null,
        );
      case HomeSheetKind.route:
        return SheetRoute(
          scrollController: scrollController,
          routeArgs: args is RouteSheetArgs ? args : null,
        );
    }
  }

  String? _agentChatIdFromArgs(Object? args) {
    if (args == null) return null;
    if (args is String) return args;
    if (args is Map) return args['chatId'] as String?;
    return null;
  }

  List<MultiImageFile>? _agentImagesFromArgs(Object? args) {
    if (args is Map) {
      return args['initialImageFiles'] as List<MultiImageFile>?;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _enterAnimation,
      child: DraggableScrollableSheet(
        controller: _controller,
        initialChildSize: _initialSize,
        minChildSize: widget.minChildSize,
        maxChildSize: widget.maxChildSize,
        snap: true,
        snapSizes: const [0.2, 0.5],
        builder: (BuildContext context, ScrollController scrollController) {
          final statusBarHeight = MediaQuery.of(context).viewPadding.top;
          final bool isMaximized = _currentHeight >= 0.95;
          final double topPadding = isMaximized ? statusBarHeight + 0.0 : 16.0;

          return AnimatedContainer(
            duration: _kSheetMotionDuration,
            curve: _kSheetMotionCurve,
            padding: EdgeInsets.only(top: topPadding),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 5,
                  spreadRadius: 0,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                if (_controller.isAttached && _controller.size < 0.95) {
                  _controller.animateTo(
                    1.0,
                    duration: _kSheetMotionDuration,
                    curve: _kSheetMotionCurve,
                  );
                }
              },
              child: Material(
                color: Colors.transparent,
                child: _buildSheetBody(scrollController),
              ),
            ),
          );
        },
      ),
    );
  }
}
