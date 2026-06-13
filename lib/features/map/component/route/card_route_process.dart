import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/shared/theme/light_theme.dart';

// -----------------------------------------------------------------------------
// ルートの 1 ステップを表示するカード (file_system: component/route/card_route_process.dart)
// デザイン: 距離 + 矢印 + 指示文（例: 20m ↑ 東に進む）
// -----------------------------------------------------------------------------

/// 道順の 1 区間を表すデータ
class RouteProcessStep {
  final String distance;
  final String directionSymbol;
  final String instruction;

  const RouteProcessStep({
    required this.distance,
    required this.directionSymbol,
    required this.instruction,
  });
}

/// 1 ステップ分の道順カード
class CardRouteProcess extends StatelessWidget {
  final RouteProcessStep step;
  final bool isHighlighted;

  const CardRouteProcess({
    super.key,
    required this.step,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Symbols.circle,
            size: 8,
            color: isHighlighted ? Theme.of(context).colorScheme.primary : gray,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${step.distance} ${step.directionSymbol} ${step.instruction}',
              style: TextStyle(
                fontSize: 14,
                color: black,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
