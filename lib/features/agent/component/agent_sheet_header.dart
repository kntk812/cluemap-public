import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/shared/theme/light_theme.dart';

class AgentSheetHeader extends StatelessWidget {
  const AgentSheetHeader({
    super.key,
    required this.onMenuPressed,
    required this.onClosePressed,
    this.dragController,
  });
  final VoidCallback onMenuPressed;
  final VoidCallback onClosePressed;
  final DraggableScrollableController? dragController;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          style:
              IconButton.styleFrom(iconSize: 48, fixedSize: const Size(52, 52)),
          icon: const Icon(
            Symbols.menu_rounded,
            weight: 400,
            opticalSize: 24,
            size: 36,
            color: gray,
          ),
          onPressed: onMenuPressed,
        ),
        IconButton(
          style:
              IconButton.styleFrom(iconSize: 48, fixedSize: const Size(52, 52)),
          icon: const Icon(
            Symbols.close_rounded,
            weight: 400,
            opticalSize: 24,
            size: 36,
            color: gray,
          ),
          onPressed: onClosePressed,
        ),
      ],
    );

    if (dragController == null || !dragController!.isAttached) {
      return content;
    }

    const snapSizes = [0.2, 0.5, 1.0]; // match home_modal's DraggableScrollableSheet

    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (!dragController!.isAttached) return;
        final screenHeight = MediaQuery.of(context).size.height;
        final currentSize = dragController!.size;
        final deltaInSize = details.delta.dy / screenHeight;
        final newSize = (currentSize - deltaInSize).clamp(0.2, 1.0);
        dragController!.jumpTo(newSize);
      },
      onVerticalDragEnd: (_) {
        if (!dragController!.isAttached) return;
        final current = dragController!.size;
        final nearest = snapSizes
            .reduce((a, b) => (a - current).abs() < (b - current).abs() ? a : b);
        dragController!.animateTo(
          nearest,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      },
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }
}
