/// Thrown or returned when transit routing was requested but no provider is configured.
class TransitDirectionsNotConfiguredException implements Exception {
  TransitDirectionsNotConfiguredException();

  @override
  String toString() => 'TransitDirectionsNotConfiguredException';
}
