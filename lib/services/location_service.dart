import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:tracking_cuaca/core/errors/weather_exception.dart';

class Coordinates {
  final double lat;
  final double lon;

  const Coordinates({required this.lat, required this.lon});
}

class LocationService {
  /// Detects current device coordinates with safe permission & service checks.
  Future<Coordinates> getCurrentCoordinates() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw WeatherException.locationDisabled();
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw WeatherException.locationDenied(permanently: false);
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw WeatherException.locationDenied(permanently: true);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return Coordinates(lat: position.latitude, lon: position.longitude);
    } on WeatherException {
      rethrow;
    } on TimeoutException {
      throw WeatherException.timeout(
        'Gagal mendapatkan koordinat GPS tepat waktu.',
      );
    } catch (e) {
      throw WeatherException.locationDenied(permanently: false);
    }
  }
}

