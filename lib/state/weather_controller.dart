import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tracking_cuaca/core/errors/weather_exception.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/services/location_service.dart';
import 'package:tracking_cuaca/services/storage_service.dart';
import 'package:tracking_cuaca/services/weather_api_service.dart';

enum WeatherViewStatus {
  initial,
  loading,
  loaded,
  empty,
  error,
}

class WeatherController extends ChangeNotifier {
  final WeatherApiService _apiService;
  final LocationService _locationService;
  final StorageService _storageService;

  WeatherController({
    WeatherApiService? apiService,
    LocationService? locationService,
    StorageService? storageService,
  })  : _apiService = apiService ?? WeatherApiService(),
        _locationService = locationService ?? LocationService(),
        _storageService = storageService ?? StorageService();

  WeatherViewStatus _status = WeatherViewStatus.initial;
  WeatherBundle? _weather;
  WeatherException? _error;
  TemperatureUnit _unit = TemperatureUnit.celsius;
  List<SavedCity> _favorites = const [];
  List<SavedCity> _recents = const [];
  List<CitySuggestion> _suggestions = const [];
  bool _isSearchingSuggestions = false;
  bool _isLocating = false;
  String? _locationNotice;

  Timer? _debounceTimer;
  int _requestToken = 0;
  int _suggestionToken = 0;
  bool _disposed = false;

  Future<void> Function()? _lastAction;

  WeatherViewStatus get status => _status;
  WeatherBundle? get weather => _weather;
  WeatherException? get error => _error;
  TemperatureUnit get unit => _unit;
  List<SavedCity> get favorites => _favorites;
  List<SavedCity> get recents => _recents;
  List<CitySuggestion> get suggestions => _suggestions;
  bool get isSearchingSuggestions => _isSearchingSuggestions;
  bool get isLocating => _isLocating;
  String? get locationNotice => _locationNotice;

  bool get isCurrentFavorite {
    final current = _weather?.current;
    if (current == null) return false;
    final key = SavedCity(
      name: current.cityName,
      countryCode: current.countryCode,
    ).key;
    return _favorites.any((c) => c.key == key);
  }

  /// Initializes local preferences and attempts automatic location or last viewed city.
  Future<void> initialize({bool autoDetectLocation = true}) async {
    _unit = await _storageService.loadTemperatureUnit();
    _favorites = await _storageService.loadFavorites();
    _recents = await _storageService.loadRecentSearches();
    final lastCity = await _storageService.loadLastCity();
    _safeNotify();

    if (lastCity != null) {
      if (lastCity.lat != null && lastCity.lon != null) {
        await fetchByCoords(lastCity.lat!, lastCity.lon!);
      } else {
        await fetchByCity(lastCity.name);
      }
      return;
    }

    if (autoDetectLocation) {
      await fetchByCurrentLocation(fallbackToEmptyOnDeny: true);
    } else {
      _status = WeatherViewStatus.empty;
      _safeNotify();
    }
  }

  /// Debounced city search autocomplete (400ms).
  void onSearchQueryChanged(String query) {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      _suggestions = const [];
      _isSearchingSuggestions = false;
      _safeNotify();
      return;
    }

    _isSearchingSuggestions = true;
    _safeNotify();

    _debounceTimer = Timer(const Duration(milliseconds: 400), () async {
      final token = ++_suggestionToken;
      final results = await _apiService.searchCities(trimmed);
      if (_disposed || token != _suggestionToken) return;
      _suggestions = results;
      _isSearchingSuggestions = false;
      _safeNotify();
    });
  }

  void clearSuggestions() {
    _debounceTimer?.cancel();
    _suggestions = const [];
    _isSearchingSuggestions = false;
    _safeNotify();
  }

  void dismissLocationNotice() {
    if (_locationNotice != null) {
      _locationNotice = null;
      _safeNotify();
    }
  }

  /// Loads weather by city name.
  Future<void> fetchByCity(String city) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return;

    clearSuggestions();
    _locationNotice = null;
    _lastAction = () => fetchByCity(trimmed);

    await _runWeatherRequest(() => _apiService.fetchWeatherByCity(trimmed));
  }

  /// Loads weather by coordinates (from suggestion, favorite, or GPS).
  Future<void> fetchByCoords(double lat, double lon) async {
    clearSuggestions();
    _locationNotice = null;
    _lastAction = () => fetchByCoords(lat, lon);

    await _runWeatherRequest(() => _apiService.fetchWeatherByCoords(lat, lon));
  }

  /// Detects user's current GPS location with graceful fallback if denied/disabled.
  Future<void> fetchByCurrentLocation({
    bool fallbackToEmptyOnDeny = false,
  }) async {
    clearSuggestions();
    _isLocating = true;
    _locationNotice = null;
    if (_weather == null) {
      _status = WeatherViewStatus.loading;
    }
    _safeNotify();

    try {
      final coords = await _locationService.getCurrentCoordinates();
      if (_disposed) return;
      _isLocating = false;
      await fetchByCoords(coords.lat, coords.lon);
    } on WeatherException catch (e) {
      if (_disposed) return;
      _isLocating = false;
      if (fallbackToEmptyOnDeny && _weather == null) {
        _status = WeatherViewStatus.empty;
        _locationNotice = e.message;
        _error = null;
      } else if (_weather != null) {
        _locationNotice = e.message;
      } else {
        _status = WeatherViewStatus.empty;
        _locationNotice = e.message;
      }
      _safeNotify();
    }
  }

  /// Retries the most recent failed weather request.
  Future<void> retryLastRequest() async {
    if (_lastAction != null) {
      await _lastAction!();
    } else {
      await fetchByCurrentLocation(fallbackToEmptyOnDeny: true);
    }
  }

  /// Pull-to-refresh for currently displayed city.
  Future<void> refresh() async {
    final current = _weather?.current;
    if (current != null) {
      await fetchByCoords(current.lat, current.lon);
    } else if (_lastAction != null) {
      await _lastAction!();
    }
  }

  /// Toggles °C / °F and persists preference.
  Future<void> toggleUnit() async {
    _unit = _unit == TemperatureUnit.celsius
        ? TemperatureUnit.fahrenheit
        : TemperatureUnit.celsius;
    _safeNotify();
    await _storageService.saveTemperatureUnit(_unit);
  }

  /// Adds or removes the currently viewed city from favorites.
  Future<void> toggleCurrentFavorite() async {
    final current = _weather?.current;
    if (current == null) return;

    final city = SavedCity(
      name: current.cityName,
      countryCode: current.countryCode,
      lat: current.lat,
      lon: current.lon,
    );

    final exists = _favorites.any((c) => c.key == city.key);
    if (exists) {
      _favorites = _favorites.where((c) => c.key != city.key).toList();
    } else {
      _favorites = [city, ..._favorites];
    }
    _safeNotify();
    await _storageService.saveFavorites(_favorites);
  }

  Future<void> removeFavorite(SavedCity city) async {
    _favorites = _favorites.where((c) => c.key != city.key).toList();
    _safeNotify();
    await _storageService.saveFavorites(_favorites);
  }

  Future<void> clearRecentSearches() async {
    _recents = const [];
    _safeNotify();
    await _storageService.clearRecentSearches();
  }

  Future<void> _runWeatherRequest(
    Future<WeatherBundle> Function() loader,
  ) async {
    final token = ++_requestToken;
    _status = WeatherViewStatus.loading;
    _error = null;
    _safeNotify();

    try {
      final bundle = await loader();
      if (_disposed || token != _requestToken) return;

      _weather = bundle;
      _status = WeatherViewStatus.loaded;
      _error = null;

      final savedCity = SavedCity(
        name: bundle.current.cityName,
        countryCode: bundle.current.countryCode,
        lat: bundle.current.lat,
        lon: bundle.current.lon,
      );
      _recents = await _storageService.addRecentSearch(savedCity);
      await _storageService.saveLastCity(savedCity);

      if (!_disposed) {
        _safeNotify();
      }
    } on WeatherException catch (e) {
      if (_disposed || token != _requestToken) return;
      _error = e;
      _status = WeatherViewStatus.error;
      _safeNotify();
    } catch (e) {
      if (_disposed || token != _requestToken) return;
      _error = WeatherException.unknown(e.toString());
      _status = WeatherViewStatus.error;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    _apiService.dispose();
    super.dispose();
  }
}

