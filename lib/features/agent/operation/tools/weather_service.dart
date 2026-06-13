import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Fetches current weather from Open-Meteo API (no API key required).
/// Returns a Map for the Composer to inject into prompts.
class WeatherService {
  /// Fetches current weather at the given coordinates.
  /// Returns `{ temperature, weatherCode, precipitation }` on success.
  /// Returns empty Map on error (logged via debugPrint).
  static Future<Map<String, dynamic>> fetchWeather(double lat, double lng) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat'
      '&longitude=$lng'
      '&current=temperature_2m,weather_code,precipitation',
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint('WeatherService: API error ${response.statusCode}');
        }
        return {};
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>?;

      if (current == null) {
        if (kDebugMode) {
          debugPrint('WeatherService: no current data in response');
        }
        return {};
      }

      final temperature = current['temperature_2m'];
      final weatherCode = current['weather_code'];
      final precipitation = current['precipitation'];

      return {
        'temperature': temperature is num ? temperature.toDouble() : null,
        'weatherCode': weatherCode is int ? weatherCode : null,
        'precipitation': precipitation is num ? precipitation.toDouble() : null,
      };
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('WeatherService: fetch error $e\n$st');
      }
      return {};
    }
  }
}
