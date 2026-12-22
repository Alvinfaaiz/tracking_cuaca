import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:tracking_cuaca/core/config/api_config.dart';
import 'package:tracking_cuaca/core/errors/weather_exception.dart';
import 'package:tracking_cuaca/models/weather_models.dart';

class WeatherApiService {
  final http.Client _client;
  final String _apiKey;

  WeatherApiService({
    http.Client? client,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiConfig.openWeatherApiKey;

  void dispose() {
    _client.close();
  }

  /// Fetches full weather bundle (current + hourly + daily + optional UV) by city name.
  Future<WeatherBundle> fetchWeatherByCity(String city) async {
    _ensureApiKeyConfigured();
    final trimmed = city.trim();
    if (trimmed.isEmpty) {
      throw WeatherException.cityNotFound(city);
    }

    final uri = Uri.https(
      ApiConfig.openWeatherHost,
      '/data/2.5/weather',
      {
        'q': trimmed,
        'appid': _apiKey,
        'units': 'metric',
        'lang': 'id',
      },
    );

    final currentJson = await _getJsonMap(uri, cityContext: trimmed);
    final current = CurrentWeather.fromOpenWeatherJson(currentJson);
    return _enrichWithForecastAndUv(current);
  }

  /// Fetches full weather bundle by coordinates.
  Future<WeatherBundle> fetchWeatherByCoords(double lat, double lon) async {
    _ensureApiKeyConfigured();
    final uri = Uri.https(
      ApiConfig.openWeatherHost,
      '/data/2.5/weather',
      {
        'lat': lat.toStringAsFixed(4),
        'lon': lon.toStringAsFixed(4),
        'appid': _apiKey,
        'units': 'metric',
        'lang': 'id',
      },
    );

    final currentJson = await _getJsonMap(uri);
    final current = CurrentWeather.fromOpenWeatherJson(currentJson);
    return _enrichWithForecastAndUv(current);
  }

  /// Autocomplete city search using OpenWeatherMap Geocoding API.
  Future<List<CitySuggestion>> searchCities(String query) async {
    if (!ApiConfig.isConfiguredKey(_apiKey)) return const [];
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final uri = Uri.https(
      ApiConfig.openWeatherHost,
      '/geo/1.0/direct',
      {
        'q': trimmed,
        'limit': '6',
        'appid': _apiKey,
      },
    );

    try {
      final response =
          await _client.get(uri).timeout(ApiConfig.requestTimeout);
      if (response.statusCode != 200) return const [];

      final decoded = json.decode(response.body);
      if (decoded is! List) return const [];

      final seen = <String>{};
      final results = <CitySuggestion>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final suggestion = CitySuggestion.fromJson(item);
          final dedupKey = suggestion.displayLabel.toLowerCase();
          if (suggestion.name.isNotEmpty && seen.add(dedupKey)) {
            results.add(suggestion);
          }
        }
      }
      return results;
    } catch (_) {
      // Autocomplete is non-critical; fail silently so user can still submit manually.
      return const [];
    }
  }

  Future<WeatherBundle> _enrichWithForecastAndUv(CurrentWeather current) async {
    final results = await Future.wait<dynamic>([
      _fetchForecastSafe(current.lat, current.lon, current.timezoneOffsetSeconds),
      _fetchUvIndexSafe(current.lat, current.lon),
    ]);

    final forecastData = results[0] as _ForecastResult;
    final uvIndex = results[1] as double?;

    // Improve today's min/max using forecast data when OpenWeather /weather returns identical min/max.
    var enrichedCurrent = current.copyWith(uvIndex: uvIndex);
    if (forecastData.daily.isNotEmpty) {
      final cityNow = current.localDateTime;
      final todayForecast = forecastData.daily.first;
      final isSameDay = todayForecast.dateLocal.year == cityNow.year &&
          todayForecast.dateLocal.month == cityNow.month &&
          todayForecast.dateLocal.day == cityNow.day;
      if (isSameDay) {
        final mergedMin = [
          current.tempCelsius,
          current.tempMinCelsius,
          todayForecast.tempMinCelsius,
        ].reduce((a, b) => a < b ? a : b);
        final mergedMax = [
          current.tempCelsius,
          current.tempMaxCelsius,
          todayForecast.tempMaxCelsius,
        ].reduce((a, b) => a > b ? a : b);

        enrichedCurrent = CurrentWeather(
          cityName: enrichedCurrent.cityName,
          countryCode: enrichedCurrent.countryCode,
          lat: enrichedCurrent.lat,
          lon: enrichedCurrent.lon,
          tempCelsius: enrichedCurrent.tempCelsius,
          feelsLikeCelsius: enrichedCurrent.feelsLikeCelsius,
          tempMinCelsius: mergedMin,
          tempMaxCelsius: mergedMax,
          humidity: enrichedCurrent.humidity,
          pressure: enrichedCurrent.pressure,
          visibilityMeters: enrichedCurrent.visibilityMeters,
          windSpeedMs: enrichedCurrent.windSpeedMs,
          windDeg: enrichedCurrent.windDeg,
          cloudiness: enrichedCurrent.cloudiness,
          conditionId: enrichedCurrent.conditionId,
          conditionMain: enrichedCurrent.conditionMain,
          conditionDescription: enrichedCurrent.conditionDescription,
          iconCode: enrichedCurrent.iconCode,
          timezoneOffsetSeconds: enrichedCurrent.timezoneOffsetSeconds,
          dtUtcSeconds: enrichedCurrent.dtUtcSeconds,
          sunriseUtcSeconds: enrichedCurrent.sunriseUtcSeconds,
          sunsetUtcSeconds: enrichedCurrent.sunsetUtcSeconds,
          uvIndex: enrichedCurrent.uvIndex,
        );
      }
    }

    return WeatherBundle(
      current: enrichedCurrent,
      hourly: forecastData.hourly,
      daily: forecastData.daily,
      fetchedAt: DateTime.now(),
    );
  }

  Future<_ForecastResult> _fetchForecastSafe(
    double lat,
    double lon,
    int fallbackTimezoneOffset,
  ) async {
    final uri = Uri.https(
      ApiConfig.openWeatherHost,
      '/data/2.5/forecast',
      {
        'lat': lat.toStringAsFixed(4),
        'lon': lon.toStringAsFixed(4),
        'appid': _apiKey,
        'units': 'metric',
        'lang': 'id',
      },
    );

    try {
      final jsonMap = await _getJsonMap(uri);
      final cityObj = (jsonMap['city'] as Map<String, dynamic>?) ?? const {};
      final timezoneOffset =
          (cityObj['timezone'] as num?)?.toInt() ?? fallbackTimezoneOffset;
      final list = (jsonMap['list'] as List?) ?? const [];

      final allHourly = list
          .whereType<Map<String, dynamic>>()
          .map((e) => HourlyForecastItem.fromOpenWeatherJson(e, timezoneOffset))
          .toList();

      final hourlyNext24h = allHourly.take(8).toList();
      final daily = _aggregateDailyForecast(allHourly);

      return _ForecastResult(hourly: hourlyNext24h, daily: daily);
    } catch (_) {
      return const _ForecastResult(hourly: [], daily: []);
    }
  }

  /// Aggregates 3-hour forecast items into daily min/max & representative condition.
  List<DailyForecastItem> _aggregateDailyForecast(
    List<HourlyForecastItem> items,
  ) {
    if (items.isEmpty) return const [];

    final grouped = <String, List<HourlyForecastItem>>{};
    for (final item in items) {
      final local = item.localDateTime;
      final key =
          '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final result = <DailyForecastItem>[];
    for (final entries in grouped.values) {
      if (entries.isEmpty) continue;
      final firstLocal = entries.first.localDateTime;
      final dateLocal =
          DateTime.utc(firstLocal.year, firstLocal.month, firstLocal.day);

      double minTemp = entries.first.tempCelsius;
      double maxTemp = entries.first.tempCelsius;
      double maxPop = 0.0;
      int humiditySum = 0;
      double maxWind = 0.0;

      // Pick representative condition closest to midday (12:00 local).
      HourlyForecastItem representative = entries.first;
      int bestMiddayDistance = (representative.localDateTime.hour - 12).abs();

      for (final item in entries) {
        if (item.tempCelsius < minTemp) minTemp = item.tempCelsius;
        if (item.tempCelsius > maxTemp) maxTemp = item.tempCelsius;
        if (item.pop > maxPop) maxPop = item.pop;
        humiditySum += item.humidity;
        if (item.windSpeedMs > maxWind) maxWind = item.windSpeedMs;

        final dist = (item.localDateTime.hour - 12).abs();
        if (dist < bestMiddayDistance) {
          bestMiddayDistance = dist;
          representative = item;
        }
      }

      // Normalize daytime icon for daily summary.
      final dayIcon = representative.iconCode.endsWith('n')
          ? '${representative.iconCode.substring(0, representative.iconCode.length - 1)}d'
          : representative.iconCode;

      result.add(
        DailyForecastItem(
          dateLocal: dateLocal,
          tempMinCelsius: minTemp,
          tempMaxCelsius: maxTemp,
          conditionId: representative.conditionId,
          conditionMain: representative.conditionMain,
          conditionDescription: representative.conditionDescription,
          iconCode: dayIcon,
          maxPop: maxPop,
          avgHumidity: (humiditySum / entries.length).round(),
          maxWindSpeedMs: maxWind,
        ),
      );
    }

    return result.take(5).toList();
  }

  /// Best-effort UV index enrichment via Open-Meteo (free, no key required).
  Future<double?> _fetchUvIndexSafe(double lat, double lon) async {
    final uri = Uri.https(
      ApiConfig.openMeteoHost,
      '/v1/forecast',
      {
        'latitude': lat.toStringAsFixed(4),
        'longitude': lon.toStringAsFixed(4),
        'current': 'uv_index',
        'timezone': 'auto',
        'forecast_days': '1',
      },
    );

    try {
      final response =
          await _client.get(uri).timeout(ApiConfig.uvRequestTimeout);
      if (response.statusCode != 200) return null;
      final decoded = json.decode(response.body);
      if (decoded is Map<String, dynamic>) {
        final current = decoded['current'];
        if (current is Map<String, dynamic>) {
          return (current['uv_index'] as num?)?.toDouble();
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  void _ensureApiKeyConfigured() {
    if (!ApiConfig.isConfiguredKey(_apiKey)) {
      throw WeatherException.unauthorized();
    }
  }

  Future<Map<String, dynamic>> _getJsonMap(
    Uri uri, {
    String? cityContext,
  }) async {
    try {
      final response = await _client.get(uri).timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        throw WeatherException.unknown('Format respons tidak valid.');
      }

      if (response.statusCode == 404) {
        throw WeatherException.cityNotFound(cityContext ?? 'Lokasi');
      }
      if (response.statusCode == 401) {
        throw WeatherException.unauthorized();
      }
      if (response.statusCode == 429) {
        throw WeatherException.rateLimited();
      }
      if (response.statusCode >= 500) {
        throw WeatherException.server(response.statusCode);
      }

      throw WeatherException.unknown('HTTP ${response.statusCode}');
    } on WeatherException {
      rethrow;
    } on TimeoutException catch (e) {
      throw WeatherException.timeout(e.message);
    } on SocketException catch (e) {
      throw WeatherException.network(e.message);
    } on http.ClientException catch (e) {
      throw WeatherException.network(e.message);
    } on FormatException catch (e) {
      throw WeatherException.unknown(e.message);
    } catch (e) {
      throw WeatherException.unknown(e.toString());
    }
  }
}

class _ForecastResult {
  final List<HourlyForecastItem> hourly;
  final List<DailyForecastItem> daily;

  const _ForecastResult({
    required this.hourly,
    required this.daily,
  });
}

