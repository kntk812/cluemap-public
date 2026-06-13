import 'package:flutter/material.dart';

import 'package:cluemap/shared/request_modal/offline/offline_modal_sheet.dart';

/// オフライン状態を通知するモーダルを表示する。
Future<void> showOfflineModal(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: const OfflineModalSheet(),
      );
    },
  );
}
