import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/features/map/operation/map_pin.dart';
import 'package:cluemap/features/map/state_map.dart';

final sheetStackProvider =
    NotifierProvider<SheetStackNotifier, List<ModalLayer>>(
  SheetStackNotifier.new,
);

/// Default sheet height fraction for a new stack layer (see [SheetStackNotifier.push]).
double defaultSavedSizeForHomeSheetKind(HomeSheetKind kind) {
  switch (kind) {
    case HomeSheetKind.agent:
      return 1.0;
    case HomeSheetKind.place:
    case HomeSheetKind.route:
      return 0.5;
  }
}

enum HomeSheetKind {
  agent,
  place,
  route,
}

@immutable
class ModalLayer {
  const ModalLayer({
    required this.id,
    required this.kind,
    this.args,
    this.savedSize = 0.5,
  });

  final String id;
  final HomeSheetKind kind;
  final Object? args;
  final double savedSize;

  ModalLayer copyWith({
    String? id,
    HomeSheetKind? kind,
    Object? args,
    bool clearArgs = false,
    double? savedSize,
  }) {
    return ModalLayer(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      args: clearArgs ? null : (args ?? this.args),
      savedSize: savedSize ?? this.savedSize,
    );
  }
}

class SheetStackNotifier extends Notifier<List<ModalLayer>> {
  int _idCounter = 0;

  /// Latest extent from the active (top) [DraggableScrollableSheet], via
  /// [reportTopExtent]. Used when [push] is called with `currentTopExtent: null`
  /// so the sheet below the new layer can persist its size.
  double? _lastReportedTopExtent;

  @override
  List<ModalLayer> build() => const [];

  /// Call from the stack overlay when the top sheet's extent changes (e.g.
  /// [DraggableScrollableController] listener) so [push] can fall back when
  /// `currentTopExtent` is omitted.
  void reportTopExtent(double extent) {
    _lastReportedTopExtent = extent;
  }

  void push(
    HomeSheetKind kind, {
    Object? args,
    required double? currentTopExtent,
  }) {
    final current = state;

    if (current.isNotEmpty &&
        current.last.kind == HomeSheetKind.place &&
        kind == HomeSheetKind.place) {
      final updatedTop = current.last.copyWith(args: args);
      state = [...current.sublist(0, current.length - 1), updatedTop];
      return;
    }

    final next = [...current];
    if (next.isNotEmpty) {
      final extentToUse = currentTopExtent ?? _lastReportedTopExtent;
      if (extentToUse != null) {
        final top = next.last;
        next[next.length - 1] = top.copyWith(savedSize: extentToUse);
      }
    }

    final initialSize = defaultSavedSizeForHomeSheetKind(kind);
    next.add(
      ModalLayer(
        id: 'layer_${_idCounter++}',
        kind: kind,
        args: args,
        savedSize: initialSize,
      ),
    );
    state = next;
  }

  void pop() {
    if (state.isEmpty) return;
    _lastReportedTopExtent = null;
    final poppedLayer = state.last;
    final next = state.sublist(0, state.length - 1);
    state = next;

    if (poppedLayer.kind == HomeSheetKind.place || poppedLayer.kind == HomeSheetKind.agent) {
      deleteAllPins(
        ref.read(pointAnnotationManagerProvider),
        ref.read(mapboxMapProvider),
      );
    } else if (poppedLayer.kind == HomeSheetKind.route) {
      ref.read(mapRoutePreviewProvider.notifier).state = null;
    }

    if (next.isEmpty) {
      _applyEmptyStackSideEffects();
    }
  }

  void _applyEmptyStackSideEffects() {
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(selectedAgentChatIdProvider.notifier).state = null;
  }
}
