import 'package:url_launcher/url_launcher.dart';

import 'package:cluemap/features/map/component/route/route_models.dart';

/// Builds a Google Maps directions URL for the current [RouteMode].
///
/// Opens in the Maps app or browser via [launchRouteInExternalMaps].
Uri googleMapsDirectionsUri({
  required double originLatitude,
  required double originLongitude,
  required double destinationLatitude,
  required double destinationLongitude,
  required RouteMode mode,
}) {
  final travelmode = switch (mode) {
    RouteMode.car => 'driving',
    RouteMode.walk => 'walking',
    RouteMode.bike => 'bicycling',
    RouteMode.transit => 'transit',
  };
  return Uri.https(
    'www.google.com',
    '/maps/dir/',
    <String, String>{
      'api': '1',
      'origin': '$originLatitude,$originLongitude',
      'destination': '$destinationLatitude,$destinationLongitude',
      'travelmode': travelmode,
    },
  );
}

/// Launches Google Maps (or browser) with directions; returns whether launch was attempted.
Future<bool> launchRouteInExternalMaps({
  required double originLatitude,
  required double originLongitude,
  required double destinationLatitude,
  required double destinationLongitude,
  required RouteMode mode,
}) async {
  final uri = googleMapsDirectionsUri(
    originLatitude: originLatitude,
    originLongitude: originLongitude,
    destinationLatitude: destinationLatitude,
    destinationLongitude: destinationLongitude,
    mode: mode,
  );
  try {
    // canLaunchUrl is strict on Android 11+ and iOS 9+ about package visibility.
    // Since this is a standard https link, the OS will handle it (browser or Maps app).
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    return false;
  }
}
