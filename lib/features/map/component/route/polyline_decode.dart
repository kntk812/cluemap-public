import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

/// Decodes a Mapbox Directions [polyline](https://docs.mapbox.com/api/navigation/directions/#route-object)
/// geometry string (precision 5).
List<Position> decodeEncodedPolyline(String encoded) {
  final List<Position> out = [];
  var index = 0;
  var lat = 0;
  var lng = 0;
  final len = encoded.length;

  while (index < len) {
    var b = 0;
    var shift = 0;
    var result = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    final dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lat += dlat;

    shift = 0;
    result = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    final dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lng += dlng;

    out.add(Position(lng / 1e5, lat / 1e5));
  }
  return out;
}
