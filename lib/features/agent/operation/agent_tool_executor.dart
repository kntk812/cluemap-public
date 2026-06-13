import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/agent/component/input_area/search_suggestion/mapbox_search_service.dart';
import 'package:cluemap/features/agent/operation/generate_ai/helper/agent_tool.dart';
import 'package:cluemap/features/agent/operation/tools/weather_service.dart';

/// Executes tool calls from the Input Analyzer. Phase 2: search_place, get_weather.
class AgentToolExecutor {
  static Future<List<ToolResult>> execute(
    List<ToolCall> calls, {
    WidgetRef? ref,
  }) async {
    if (calls.isEmpty) return [];

    final results = <ToolResult>[];
    for (final call in calls) {
      if (call.name == 'echo') {
        results.add(ToolResult(
          toolName: 'echo',
          data: {'echo': call.args, 'status': 'ok'},
        ));
      } else if (call.name == 'search_place') {
        final searchResult = await _executeSearchPlace(call.args);
        results.add(searchResult);
      } else if (call.name == 'get_weather') {
        final weatherResult = await _executeGetWeather(call.args);
        results.add(weatherResult);
      }
      // Other tool names are skipped (unsupported)
    }
    return results;
  }

  static Future<ToolResult> _executeSearchPlace(Map<String, dynamic> args) async {
    final area = args['area'] as String? ?? '';
    final keywordsRaw = args['keywords'];
    final keywords = keywordsRaw is List
        ? keywordsRaw.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList()
        : <String>[];
    final context = args['context'] as String? ?? '';

    final queryParts = [
      area.trim(),
      ...keywords,
      if (context.trim().isNotEmpty) context.trim(),
    ];
    final query = queryParts.where((s) => s.isNotEmpty).join(' ');

    if (query.isEmpty) {
      return ToolResult(
        toolName: 'search_place',
        data: {'places': [], 'error': 'Empty search query'},
      );
    }

    try {
      final service = MapboxSearchService();
      final suggestions = await service.fetchSuggestions(query);
      final top3 = suggestions.take(3).toList();

      final places = <Map<String, dynamic>>[];
      for (final s in top3) {
        final retrieved = await service.retrieveFeature(s.id);
        if (retrieved != null &&
            retrieved.lat != null &&
            retrieved.lng != null &&
            retrieved.lat != 0.0 &&
            retrieved.lng != 0.0) {
          places.add({
            'mapboxId': retrieved.id,
            'name': retrieved.title,
            'lat': retrieved.lat,
            'lng': retrieved.lng,
            'subTitle': retrieved.subTitle,
          });
        }
      }

      return ToolResult(
        toolName: 'search_place',
        data: {
          'places': places,
          if (places.isEmpty) 'error': 'no_places_resolved',
        },
      );
    } catch (e, st) {
      debugPrint('AgentToolExecutor: search_place error: $e\n$st');
      return ToolResult(
        toolName: 'search_place',
        data: {'places': [], 'error': e.toString()},
      );
    }
  }

  static Future<ToolResult> _executeGetWeather(Map<String, dynamic> args) async {
    double? lat;
    double? lng;
    final latRaw = args['latitude'];
    final lngRaw = args['longitude'];
    if (latRaw is num && lngRaw is num) {
      lat = latRaw.toDouble();
      lng = lngRaw.toDouble();
    }

    if (lat == null || lng == null) {
      final placeName = args['place_name'] as String? ?? '';
      if (placeName.trim().isEmpty) {
        return ToolResult(
          toolName: 'get_weather',
          data: {'error': 'Provide latitude/longitude or place_name'},
        );
      }

      try {
        final service = MapboxSearchService();
        final suggestions = await service.fetchSuggestions(placeName.trim());
        if (suggestions.isEmpty) {
          return ToolResult(
            toolName: 'get_weather',
            data: {'error': 'Place not found: $placeName'},
          );
        }

        final retrieved = await service.retrieveFeature(suggestions.first.id);
        if (retrieved == null ||
            retrieved.lat == null ||
            retrieved.lng == null ||
            retrieved.lat == 0.0 ||
            retrieved.lng == 0.0) {
          return ToolResult(
            toolName: 'get_weather',
            data: {'error': 'Could not get coordinates for: $placeName'},
          );
        }

        lat = retrieved.lat!;
        lng = retrieved.lng!;
      } catch (e, st) {
        debugPrint('AgentToolExecutor: get_weather place lookup error: $e\n$st');
        return ToolResult(
          toolName: 'get_weather',
          data: {'error': e.toString()},
        );
      }
    }

    final weather = await WeatherService.fetchWeather(lat, lng);
    if (weather.isEmpty) {
      return ToolResult(
        toolName: 'get_weather',
        data: {'error': 'Weather API unavailable'},
      );
    }

    return ToolResult(
      toolName: 'get_weather',
      data: weather,
    );
  }
}

