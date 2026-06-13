import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:cluemap/features/home/modal/home_modal_state.dart';
import 'package:cluemap/shared/theme/light_theme.dart';

class PlaceSheetHeader extends StatelessWidget {
  const PlaceSheetHeader({
    super.key,
    required this.ref,
    required this.name,
    required this.category,
  });

  final WidgetRef ref;
  final String name;
  final String category;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              ref.read(sheetStackProvider.notifier).pop();
            },
            icon: const Icon(Symbols.arrow_back_rounded, size: 26, color: black),
          ),
          const SizedBox(width: 4.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: black,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: gray,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: IconButton(
              onPressed: () {/* TODO: ブックマーク */},
              icon: const Icon(
                Symbols.bookmark_border_rounded,
                size: 24,
                color: black,
              ),
            ),
          ),
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: IconButton(
              onPressed: () {/* TODO: 共有 */},
              icon: const Icon(
                Symbols.share_rounded,
                size: 24,
                color: black,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              ref.read(sheetStackProvider.notifier).pop();
            },
            icon: const Icon(Symbols.close_rounded, size: 24, color: black),
          ),
        ],
      ),
    );
  }
}
