import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/map/component/route/route_weather_provider.dart';

class RouteWeatherBanner extends ConsumerWidget {
  final double latitude;
  final double longitude;

  const RouteWeatherBanner({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  IconData _getWeatherIcon(int? code) {
    if (code == null) return Symbols.cloud_rounded;
    if (code == 0) return Symbols.sunny_rounded;
    if (code >= 1 && code <= 3) return Symbols.partly_cloudy_day_rounded;
    if (code >= 45 && code <= 48) return Symbols.foggy_rounded;
    if (code >= 51 && code <= 67) return Symbols.rainy_rounded;
    if (code >= 71 && code <= 77) return Symbols.snowing_rounded;
    if (code >= 80 && code <= 82) return Symbols.rainy_heavy_rounded;
    if (code >= 85 && code <= 86) return Symbols.snowing_heavy_rounded;
    if (code >= 95) return Symbols.thunderstorm_rounded;
    return Symbols.cloud_rounded;
  }

  String _getWeatherDescription(int? code) {
    if (code == null) return '---';
    if (code == 0) return '晴れ';
    if (code >= 1 && code <= 3) return 'くもり';
    if (code >= 45 && code <= 48) return '霧';
    if (code >= 51 && code <= 67) return '雨';
    if (code >= 71 && code <= 77) return '雪';
    if (code >= 80 && code <= 82) return 'にわか雨';
    if (code >= 85 && code <= 86) return '雪';
    if (code >= 95) return '雷雨';
    return '不明';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(
      routeWeatherProvider((lat: latitude, lng: longitude)),
    );

    return weatherAsync.when(
      data: (weather) {
        if (weather.isEmpty) return const SizedBox.shrink();

        final temp = weather.temperature?.toStringAsFixed(1) ?? '--';
        final desc = _getWeatherDescription(weather.weatherCode);
        final icon = _getWeatherIcon(weather.weatherCode);

        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final textTheme = theme.textTheme;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  '$desc · $temp℃',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (weather.precipitation != null && weather.precipitation! > 0) ...[
                  const SizedBox(width: 8),
                  Text(
                    '降水量 ${weather.precipitation}mm',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
