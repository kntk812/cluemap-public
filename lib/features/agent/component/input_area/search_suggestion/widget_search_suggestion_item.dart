import 'package:cluemap/features/agent/component/input_area/search_suggestion/class_suggestion.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_symbols_icons/symbols.dart';

class WidgetSearchSuggestionItem extends StatelessWidget {
  const WidgetSearchSuggestionItem({
    super.key,
    required this.suggestion,
    this.currentPosition,
    this.onTap,
  });

  final SearchSuggestion suggestion;
  final Position? currentPosition;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _buildIcon(),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suggestion.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF202124),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (suggestion.subTitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      suggestion.subTitle!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF70757A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    IconData iconData;
    Color iconColor = const Color(0xFF70757A);
    Color bgColor = const Color(0xFFF1F3F4);

    switch (suggestion.source) {
      case SuggestionSource.history:
        iconData = Symbols.history_rounded;
        break;
      case SuggestionSource.favorite:
        iconData = Symbols.star_rounded;
        break;
      case SuggestionSource.supabase:
        iconData = Symbols.search_rounded;
        bgColor = const Color(0xFFFFEFEF);
        iconColor = const Color(0xFFD93025);
        break;
      default:
        iconData = Symbols.location_on_rounded;
    }

    final distanceStr = suggestion.formatDistance(currentPosition);

    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(iconData, color: iconColor, size: 22),
        ),
        if (distanceStr != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              distanceStr,
              style: const TextStyle(fontSize: 11, color: Color(0xFF70757A)),
            ),
          ),
      ],
    );
  }
}
