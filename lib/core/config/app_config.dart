/// Build-time configuration, supplied with `--dart-define` (or
/// `--dart-define-from-file=config/env.json`). Nothing here is committed.
class AppConfig {
  AppConfig._();

  /// Google Maps Platform key used for Places, Geocoding, Directions and
  /// Translation REST calls. Restrict it by app and API in Cloud Console.
  static const String googleMapsApiKey =
      String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  static bool get hasGoogleMapsApiKey => googleMapsApiKey.isNotEmpty;
}
