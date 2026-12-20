/// API configuration for OpenWeatherMap and optional UV enrichment.
class ApiConfig {
  const ApiConfig._();

  /// Preserved OpenWeatherMap API key (can be overridden via --dart-define=OWM_API_KEY=...).
  static const String openWeatherApiKey = String.fromEnvironment(
    'OWM_API_KEY',
    defaultValue: 'REDACTED_OPENWEATHER_API_KEY',
  );

  static const String openWeatherHost = 'api.openweathermap.org';
  static const String openMeteoHost = 'api.open-meteo.com';

  static const Duration requestTimeout = Duration(seconds: 12);
  static const Duration uvRequestTimeout = Duration(seconds: 5);
}

