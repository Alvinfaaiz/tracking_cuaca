import 'package:flutter_dotenv/flutter_dotenv.dart';

/// API configuration for OpenWeatherMap and optional UV enrichment.
class ApiConfig {
  const ApiConfig._();

  static const String _dartDefineApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: '',
  );

  /// Reads OpenWeatherMap API key from `--dart-define=OPENWEATHER_API_KEY=...`
  /// or from `.env` via `flutter_dotenv`. Never hardcode secrets here.
  static String get openWeatherApiKey {
    if (_dartDefineApiKey.trim().isNotEmpty) {
      return _dartDefineApiKey.trim();
    }
    if (dotenv.isInitialized) {
      final fromEnv = dotenv.maybeGet('OPENWEATHER_API_KEY')?.trim();
      if (fromEnv != null && fromEnv.isNotEmpty) {
        return fromEnv;
      }
    }
    return '';
  }

  static bool isConfiguredKey(String key) {
    final trimmed = key.trim();
    return trimmed.isNotEmpty && trimmed != 'YOUR_NEW_API_KEY_HERE';
  }

  static const String openWeatherHost = 'api.openweathermap.org';
  static const String openMeteoHost = 'api.open-meteo.com';

  static const Duration requestTimeout = Duration(seconds: 12);
  static const Duration uvRequestTimeout = Duration(seconds: 5);
}
