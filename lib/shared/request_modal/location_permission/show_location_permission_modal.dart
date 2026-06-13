import 'package:flutter/material.dart';

import 'package:cluemap/shared/request_modal/location_permission/location_permission_modal_sheet.dart';

/// 位置情報モーダルを表示する。許可されたら `true`。
Future<bool> showLocationPermissionModal(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // ハンドル用の上下パディング（計 ~24px+）がタイトルとの間を広げる。下スワイプで閉じる挙動は維持される。
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      void finish(bool granted) {
        final nav = Navigator.of(sheetContext);
        if (nav.canPop()) {
          nav.pop(granted);
        }
      }

      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: LocationPermissionModalSheet(onFinished: finish),
      );
    },
  );
  return result ?? false;
}
