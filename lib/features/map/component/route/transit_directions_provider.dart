import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/map/component/route/geoapify_transit_directions.dart';
import 'package:cluemap/features/map/component/route/transit_directions_port.dart';

/// Geoapify-backed transit routing when `GEOAPIFY_API_KEY` is set; otherwise null.
final transitDirectionsPortProvider = Provider<TransitDirectionsPort?>((_) {
  final key = dotenv.env['GEOAPIFY_API_KEY'] ?? '';
  if (key.trim().isEmpty) return null;
  return GeoapifyTransitDirections();
});
