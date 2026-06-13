import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/features/home/modal/home_sheet_coordinator.dart';
import 'package:cluemap/shared/image/permission_camera.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// 画面下部に表示される検索バーWidget
/// マイクボタンやカメラボタンを含む
class HomeSearchBar extends ConsumerWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(24.0, 4.0, 4.0, 4.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onPrimary,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.op10,
                    offset: const Offset(0, 10),
                    blurRadius: 24,
                  ),
                  BoxShadow(
                    color: Colors.black.op04, // 広がる薄い影
                    offset: const Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        ref.read(homeSheetCoordinatorProvider).openAgent(
                              currentTopExtent: null,
                            );
                      },
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.home_searchPlaceholder,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: gray,
                                fontWeight: FontWeight.w500,
                                ),
                        ),
                      ),
                    ),
                  ),
                  // カメラボタン
                  IconButton(
                    onPressed: () async {
                      final multiImageFile = await openCamera(context);
                      if (multiImageFile != null) {
                        final chatId = createNewAgentChat(ref);
                        ref.read(homeSheetCoordinatorProvider).openAgent(
                              chatId: chatId,
                              initialImageFiles: [multiImageFile],
                              currentTopExtent: null,
                            );
                      }
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: brandPrimary,
                      padding: EdgeInsets.zero,
                      alignment: Alignment.center,
                      shape: const CircleBorder(),
                      fixedSize: const Size(42, 42),
                    ),
                    icon: const Icon(
                      Symbols.photo_camera_rounded,
                      fill: 1,
                      weight: 400,
                      opticalSize: 24,
                      size: 26,
                      color: white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
