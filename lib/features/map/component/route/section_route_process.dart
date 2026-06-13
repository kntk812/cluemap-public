import 'package:flutter/material.dart';
import 'package:cluemap/features/map/component/route/card_route_process.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

// -----------------------------------------------------------------------------
// card_route_process をリスト表示するセクション (file_system: component/route/section_route_process.dart)
// ルート詳細のタイムライン表示で使用
// -----------------------------------------------------------------------------

/// 道順リストを表示するセクション
class SectionRouteProcess extends StatelessWidget {
  final List<RouteProcessStep> steps;
  final bool expandable;
  final bool initiallyExpanded;

  const SectionRouteProcess({
    super.key,
    required this.steps,
    this.expandable = true,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (expandable)
          ListTile(
            title: Text(l10n.route_directions),
            trailing: const Icon(Icons.expand_more),
            contentPadding: EdgeInsets.zero,
            onTap: () { /* TODO: 展開/折りたたみ */ },
          ),
        ...steps.asMap().entries.map((e) => CardRouteProcess(
              step: e.value,
              isHighlighted: false,
            )),
      ],
    );
  }
}
