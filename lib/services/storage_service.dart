import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracking_cuaca/models/weather_models.dart';

class StorageService {
  static const String _keyFavorites = 'weather_favorites_v1';
  static const String _keyRecents = 'weather_recents_v1';
  static const String _keyUnit = 'weather_temp_unit_v1';
  static const String _keyLastCity = 'weather_last_city_v1';
  static const int _maxRecents = 8;

  Future<SharedPreferences?> _prefsSafe() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<TemperatureUnit> loadTemperatureUnit() async {
    final prefs = await _prefsSafe();
    final raw = prefs?.getString(_keyUnit);
    if (raw == 'fahrenheit') return TemperatureUnit.fahrenheit;
    return TemperatureUnit.celsius;
  }

  Future<void> saveTemperatureUnit(TemperatureUnit unit) async {
    final prefs = await _prefsSafe();
    await prefs?.setString(
      _keyUnit,
      unit == TemperatureUnit.fahrenheit ? 'fahrenheit' : 'celsius',
    );
  }

  Future<List<SavedCity>> loadFavorites() async {
    return _loadCityList(_keyFavorites);
  }

  Future<void> saveFavorites(List<SavedCity> cities) async {
    await _saveCityList(_keyFavorites, cities);
  }

  Future<List<SavedCity>> loadRecentSearches() async {
    return _loadCityList(_keyRecents);
  }

  Future<List<SavedCity>> addRecentSearch(SavedCity city) async {
    final current = await loadRecentSearches();
    final filtered = current.where((c) => c.key != city.key).toList();
    final updated = [city, ...filtered].take(_maxRecents).toList();
    await _saveCityList(_keyRecents, updated);
    return updated;
  }

  Future<void> clearRecentSearches() async {
    final prefs = await _prefsSafe();
    await prefs?.remove(_keyRecents);
  }

  Future<SavedCity?> loadLastCity() async {
    final prefs = await _prefsSafe();
    final raw = prefs?.getString(_keyLastCity);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) {
        return SavedCity.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveLastCity(SavedCity city) async {
    final prefs = await _prefsSafe();
    await prefs?.setString(_keyLastCity, json.encode(city.toJson()));
  }

  Future<List<SavedCity>> _loadCityList(String key) async {
    final prefs = await _prefsSafe();
    final raw = prefs?.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(SavedCity.fromJson)
            .where((c) => c.name.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> _saveCityList(String key, List<SavedCity> cities) async {
    final prefs = await _prefsSafe();
    final encoded = json.encode(cities.map((c) => c.toJson()).toList());
    await prefs?.setString(key, encoded);
  }
}

