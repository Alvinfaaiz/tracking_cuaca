import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracking_cuaca/core/errors/weather_exception.dart';
import 'package:tracking_cuaca/core/utils/weather_formatters.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/pages/weather_home_page.dart';
import 'package:tracking_cuaca/services/weather_api_service.dart';
import 'package:tracking_cuaca/state/weather_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('WeatherFormatters', () {
    test('converts Celsius to Fahrenheit accurately', () {
      expect(WeatherFormatters.convertTemp(0, TemperatureUnit.fahrenheit), 32);
      expect(
        WeatherFormatters.convertTemp(30, TemperatureUnit.fahrenheit),
        86,
      );
      expect(
        WeatherFormatters.formatTemp(29.6, TemperatureUnit.celsius, showUnit: true),
        '30°C',
      );
      expect(
        WeatherFormatters.formatTemp(30, TemperatureUnit.fahrenheit, showUnit: true),
        '86°F',
      );
    });

    test('formats wind direction, visibility, and UTC offset', () {
      expect(WeatherFormatters.windDirectionLabel(0), 'Utara');
      expect(WeatherFormatters.windDirectionLabel(90), 'Timur');
      expect(WeatherFormatters.windDirectionShort(225), 'BD');
      expect(WeatherFormatters.formatVisibility(10000), '10 km');
      expect(WeatherFormatters.formatVisibility(850), '850 m');
      expect(WeatherFormatters.formatUtcOffset(25200), 'UTC+7');
      expect(WeatherFormatters.formatUtcOffset(-18000), 'UTC-5');
    });
  });

  group('WeatherApiService', () {
    test('parses current temp, feels_like, hourly and daily forecasts', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/data/2.5/weather') {
          return http.Response(
            json.encode({
              'name': 'Jakarta',
              'sys': {
                'country': 'ID',
                'sunrise': 1700000000,
                'sunset': 1700043200,
              },
              'coord': {'lat': -6.2, 'lon': 106.8},
              'main': {
                'temp': 31.2,
                'feels_like': 35.8,
                'temp_min': 29.0,
                'temp_max': 32.5,
                'humidity': 74,
                'pressure': 1009,
              },
              'visibility': 9000,
              'wind': {'speed': 4.2, 'deg': 135},
              'clouds': {'all': 40},
              'weather': [
                {
                  'id': 802,
                  'main': 'Clouds',
                  'description': 'awan tersebar',
                  'icon': '03d',
                },
              ],
              'timezone': 25200,
              'dt': 1700020000,
            }),
            200,
          );
        }

        if (request.url.path == '/data/2.5/forecast') {
          return http.Response(
            json.encode({
              'city': {'timezone': 25200},
              'list': [
                {
                  'dt': 1700023600,
                  'main': {'temp': 30.0, 'feels_like': 34.0, 'humidity': 75},
                  'weather': [
                    {
                      'id': 500,
                      'main': 'Rain',
                      'description': 'hujan ringan',
                      'icon': '10d',
                    },
                  ],
                  'wind': {'speed': 3.5},
                  'pop': 0.45,
                },
                {
                  'dt': 1700110000,
                  'main': {'temp': 28.0, 'feels_like': 31.0, 'humidity': 80},
                  'weather': [
                    {
                      'id': 800,
                      'main': 'Clear',
                      'description': 'cerah',
                      'icon': '01d',
                    },
                  ],
                  'wind': {'speed': 2.5},
                  'pop': 0.1,
                },
              ],
            }),
            200,
          );
        }

        if (request.url.host.contains('open-meteo')) {
          return http.Response(
            json.encode({
              'current': {'uv_index': 7.2},
            }),
            200,
          );
        }

        return http.Response('Not Found', 404);
      });

      final service = WeatherApiService(client: mockClient, apiKey: 'test_key');
      final bundle = await service.fetchWeatherByCity('Jakarta');

      expect(bundle.current.cityName, 'Jakarta');
      expect(bundle.current.countryCode, 'ID');
      expect(bundle.current.tempCelsius, 31.2);
      expect(bundle.current.feelsLikeCelsius, 35.8);
      expect(bundle.current.uvIndex, 7.2);
      expect(bundle.hourly.length, 2);
      expect(bundle.daily.isNotEmpty, true);
    });

    test('maps 404 to WeatherErrorType.cityNotFound', () async {
      final mockClient = MockClient(
        (_) async => http.Response('{"message":"city not found"}', 404),
      );
      final service = WeatherApiService(client: mockClient, apiKey: 'test_key');

      expect(
        () => service.fetchWeatherByCity('KotaFiktifXYZ'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.cityNotFound,
          ),
        ),
      );
    });

    test('maps 429 to WeatherErrorType.rateLimited', () async {
      final mockClient = MockClient(
        (_) async => http.Response('{"message":"limit"}', 429),
      );
      final service = WeatherApiService(client: mockClient, apiKey: 'test_key');

      expect(
        () => service.fetchWeatherByCity('Jakarta'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.rateLimited,
          ),
        ),
      );
    });

    test('rejects unconfigured placeholder API key before network call', () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Should not perform HTTP request'),
      );
      final service = WeatherApiService(
        client: mockClient,
        apiKey: 'YOUR_NEW_API_KEY_HERE',
      );

      expect(
        () => service.fetchWeatherByCity('Jakarta'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.unauthorized,
          ),
        ),
      );
    });
  });

  group('WeatherHomePage Widget Tests', () {
    testWidgets('renders empty state and loads weather on city search',
        (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/data/2.5/weather') {
          return http.Response(
            json.encode({
              'name': 'Bandung',
              'sys': {
                'country': 'ID',
                'sunrise': 1700000000,
                'sunset': 1700043200,
              },
              'coord': {'lat': -6.91, 'lon': 107.61},
              'main': {
                'temp': 24.0,
                'feels_like': 25.0,
                'temp_min': 20.0,
                'temp_max': 27.0,
                'humidity': 68,
                'pressure': 1012,
              },
              'visibility': 10000,
              'wind': {'speed': 3.0, 'deg': 180},
              'clouds': {'all': 20},
              'weather': [
                {
                  'id': 801,
                  'main': 'Clouds',
                  'description': 'berawan sebagian',
                  'icon': '02d',
                },
              ],
              'timezone': 25200,
              'dt': 1700020000,
            }),
            200,
          );
        }
        return http.Response('{"list":[]}', 200);
      });

      final controller = WeatherController(
        apiService: WeatherApiService(client: mockClient, apiKey: 'test'),
      );
      await controller.initialize(autoDetectLocation: false);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: WeatherHomePage(
            controller: controller,
            autoInitialize: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state visible
      expect(find.text('Pantau Cuaca Secara Real-Time'), findsOneWidget);

      // Tap quick city chip "Bandung"
      await tester.tap(find.text('Bandung'));
      await tester.pumpAndSettle();

      expect(find.text('Bandung, ID'), findsOneWidget);
      expect(find.text('24°C'), findsOneWidget);
      expect(find.text('68%'), findsOneWidget);

      // Toggle °C to °F
      await tester.tap(find.text('°C'));
      await tester.pumpAndSettle();
      expect(find.text('75°F'), findsOneWidget);

      controller.dispose();
    });
  });
}
