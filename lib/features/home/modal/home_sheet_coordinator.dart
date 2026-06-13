import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/home/modal/home_modal_state.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/features/map/component/route/route_sheet_args.dart';
import 'package:cluemap/features/map/operation/map_route_origin.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

/// Push helpers for [sheetStackProvider].
///
/// Closing or popping the stack is [SheetStackNotifier.pop] (empty-stack side
/// effects are applied there). This type only talks to [sheetStackProvider], not
/// any separate Navigator-based modal state.
class HomeSheetCoordinator {
  HomeSheetCoordinator(this.ref);

  final Ref ref;

  void openAgent({
    String? chatId,
    List<MultiImageFile>? initialImageFiles,
    double? currentTopExtent,
  }) {
    Object? args;
    if (chatId != null ||
        (initialImageFiles != null && initialImageFiles.isNotEmpty)) {
      args = <String, Object?>{
        if (chatId != null) 'chatId': chatId,
        if (initialImageFiles != null && initialImageFiles.isNotEmpty)
          'initialImageFiles': initialImageFiles,
      };
    }
    ref.read(sheetStackProvider.notifier).push(
          HomeSheetKind.agent,
          args: args,
          currentTopExtent: currentTopExtent,
        );
  }

  void openPlace(MapPlace place, {double? currentTopExtent}) {
    ref.read(sheetStackProvider.notifier).push(
          HomeSheetKind.place,
          args: place,
          currentTopExtent: currentTopExtent,
        );
  }

  /// Place シートの「ルート」と同じパイプライン: 現在地解決 → 経路シートをスタックに積む。
  Future<void> openRouteForDestination(
    BuildContext context,
    WidgetRef ref,
    MapPlace destination, {
    double? currentTopExtent,
  }) async {
    final position = await resolveRouteOrigin(context, ref);
    if (!context.mounted) return;
    if (position == null) return;

    ref.read(sheetStackProvider.notifier).push(
          HomeSheetKind.route,
          args: RouteSheetArgs(
            mapPlace: destination,
            originLatitude: position.latitude,
            originLongitude: position.longitude,
          ),
          currentTopExtent: currentTopExtent,
        );
  }
}

final homeSheetCoordinatorProvider = Provider<HomeSheetCoordinator>(
  (ref) => HomeSheetCoordinator(ref),
);
