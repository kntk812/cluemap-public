import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cluemap/features/agent/operation/tools/weather_service.dart';

class RouteWeatherState {
  final double? temperature;
  final int? weatherCode;
  final double? precipitation;

  const RouteWeatherState({
    this.temperature,
    this.weatherCode,
    this.precipitation,
  });

  bool get isEmpty =>
      temperature == null && weatherCode == null && precipitation == null;
}

final routeWeatherProvider =
    FutureProvider.family<RouteWeatherState, ({double lat, double lng})>(
  (ref, args) async {
    final data = await WeatherService.fetchWeather(args.lat, args.lng);
    return RouteWeatherState(
      temperature: data['temperature'] as double?,
      weatherCode: data['weatherCode'] as int?,
      precipitation: data['precipitation'] as double?,
    );
  },
);
