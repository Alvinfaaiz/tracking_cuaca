enum TemperatureUnit {
  celsius,
  fahrenheit,
}

class CitySuggestion {
  final String name;
  final String? state;
  final String country;
  final double lat;
  final double lon;

  const CitySuggestion({
    required this.name,
    this.state,
    required this.country,
    required this.lat,
    required this.lon,
  });

  String get displayLabel {
    final parts = <String>[name];
    if (state != null && state!.trim().isNotEmpty && state != name) {
      parts.add(state!.trim());
    }
    if (country.trim().isNotEmpty) {
      parts.add(country.trim());
    }
    return parts.join(', ');
  }

  factory CitySuggestion.fromJson(Map<String, dynamic> json) {
    return CitySuggestion(
      name: (json['name'] ?? '').toString(),
      state: json['state']?.toString(),
      country: (json['country'] ?? '').toString(),
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }
}

class CurrentWeather {
  final String cityName;
  final String countryCode;
  final double lat;
  final double lon;
  final double tempCelsius;
  final double feelsLikeCelsius;
  final double tempMinCelsius;
  final double tempMaxCelsius;
  final int humidity;
  final int pressure;
  final int visibilityMeters;
  final double windSpeedMs;
  final int windDeg;
  final int cloudiness;
  final int conditionId;
  final String conditionMain;
  final String conditionDescription;
  final String iconCode;
  final int timezoneOffsetSeconds;
  final int dtUtcSeconds;
  final int sunriseUtcSeconds;
  final int sunsetUtcSeconds;
  final double? uvIndex;

  const CurrentWeather({
    required this.cityName,
    required this.countryCode,
    required this.lat,
    required this.lon,
    required this.tempCelsius,
    required this.feelsLikeCelsius,
    required this.tempMinCelsius,
    required this.tempMaxCelsius,
    required this.humidity,
    required this.pressure,
    required this.visibilityMeters,
    required this.windSpeedMs,
    required this.windDeg,
    required this.cloudiness,
    required this.conditionId,
    required this.conditionMain,
    required this.conditionDescription,
    required this.iconCode,
    required this.timezoneOffsetSeconds,
    required this.dtUtcSeconds,
    required this.sunriseUtcSeconds,
    required this.sunsetUtcSeconds,
    this.uvIndex,
  });

  bool get isNight {
    if (iconCode.endsWith('n')) return true;
    if (iconCode.endsWith('d')) return false;
    return dtUtcSeconds < sunriseUtcSeconds || dtUtcSeconds >= sunsetUtcSeconds;
  }

  DateTime get localDateTime =>
      DateTime.fromMillisecondsSinceEpoch(dtUtcSeconds * 1000, isUtc: true)
          .add(Duration(seconds: timezoneOffsetSeconds));

  DateTime get localSunrise =>
      DateTime.fromMillisecondsSinceEpoch(sunriseUtcSeconds * 1000, isUtc: true)
          .add(Duration(seconds: timezoneOffsetSeconds));

  DateTime get localSunset =>
      DateTime.fromMillisecondsSinceEpoch(sunsetUtcSeconds * 1000, isUtc: true)
          .add(Duration(seconds: timezoneOffsetSeconds));

  CurrentWeather copyWith({double? uvIndex}) {
    return CurrentWeather(
      cityName: cityName,
      countryCode: countryCode,
      lat: lat,
      lon: lon,
      tempCelsius: tempCelsius,
      feelsLikeCelsius: feelsLikeCelsius,
      tempMinCelsius: tempMinCelsius,
      tempMaxCelsius: tempMaxCelsius,
      humidity: humidity,
      pressure: pressure,
      visibilityMeters: visibilityMeters,
      windSpeedMs: windSpeedMs,
      windDeg: windDeg,
      cloudiness: cloudiness,
      conditionId: conditionId,
      conditionMain: conditionMain,
      conditionDescription: conditionDescription,
      iconCode: iconCode,
      timezoneOffsetSeconds: timezoneOffsetSeconds,
      dtUtcSeconds: dtUtcSeconds,
      sunriseUtcSeconds: sunriseUtcSeconds,
      sunsetUtcSeconds: sunsetUtcSeconds,
      uvIndex: uvIndex ?? this.uvIndex,
    );
  }

  factory CurrentWeather.fromOpenWeatherJson(
    Map<String, dynamic> json, {
    double? uvIndex,
  }) {
    final weatherList = (json['weather'] as List?) ?? const [];
    final weatherObj = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : const <String, dynamic>{};
    final mainObj = (json['main'] as Map<String, dynamic>?) ?? const {};
    final windObj = (json['wind'] as Map<String, dynamic>?) ?? const {};
    final sysObj = (json['sys'] as Map<String, dynamic>?) ?? const {};
    final coordObj = (json['coord'] as Map<String, dynamic>?) ?? const {};
    final cloudsObj = (json['clouds'] as Map<String, dynamic>?) ?? const {};

    final temp = (mainObj['temp'] as num?)?.toDouble() ?? 0.0;

    return CurrentWeather(
      cityName: (json['name'] ?? 'Lokasi Tidak Diketahui').toString(),
      countryCode: (sysObj['country'] ?? '').toString(),
      lat: (coordObj['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (coordObj['lon'] as num?)?.toDouble() ?? 0.0,
      tempCelsius: temp,
      feelsLikeCelsius: (mainObj['feels_like'] as num?)?.toDouble() ?? temp,
      tempMinCelsius: (mainObj['temp_min'] as num?)?.toDouble() ?? temp,
      tempMaxCelsius: (mainObj['temp_max'] as num?)?.toDouble() ?? temp,
      humidity: (mainObj['humidity'] as num?)?.toInt() ?? 0,
      pressure: (mainObj['pressure'] as num?)?.toInt() ?? 0,
      visibilityMeters: (json['visibility'] as num?)?.toInt() ?? 10000,
      windSpeedMs: (windObj['speed'] as num?)?.toDouble() ?? 0.0,
      windDeg: (windObj['deg'] as num?)?.toInt() ?? 0,
      cloudiness: (cloudsObj['all'] as num?)?.toInt() ?? 0,
      conditionId: (weatherObj['id'] as num?)?.toInt() ?? 800,
      conditionMain: (weatherObj['main'] ?? 'Clear').toString(),
      conditionDescription: (weatherObj['description'] ?? 'Cerah').toString(),
      iconCode: (weatherObj['icon'] ?? '01d').toString(),
      timezoneOffsetSeconds: (json['timezone'] as num?)?.toInt() ?? 0,
      dtUtcSeconds: (json['dt'] as num?)?.toInt() ??
          DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000,
      sunriseUtcSeconds: (sysObj['sunrise'] as num?)?.toInt() ?? 0,
      sunsetUtcSeconds: (sysObj['sunset'] as num?)?.toInt() ?? 0,
      uvIndex: uvIndex,
    );
  }
}

class HourlyForecastItem {
  final int dtUtcSeconds;
  final int timezoneOffsetSeconds;
  final double tempCelsius;
  final double feelsLikeCelsius;
  final int conditionId;
  final String conditionMain;
  final String conditionDescription;
  final String iconCode;
  final double pop; // 0.0 to 1.0
  final double windSpeedMs;
  final int humidity;

  const HourlyForecastItem({
    required this.dtUtcSeconds,
    required this.timezoneOffsetSeconds,
    required this.tempCelsius,
    required this.feelsLikeCelsius,
    required this.conditionId,
    required this.conditionMain,
    required this.conditionDescription,
    required this.iconCode,
    required this.pop,
    required this.windSpeedMs,
    required this.humidity,
  });

  DateTime get localDateTime =>
      DateTime.fromMillisecondsSinceEpoch(dtUtcSeconds * 1000, isUtc: true)
          .add(Duration(seconds: timezoneOffsetSeconds));

  bool get isNight => iconCode.endsWith('n');

  factory HourlyForecastItem.fromOpenWeatherJson(
    Map<String, dynamic> json,
    int timezoneOffsetSeconds,
  ) {
    final weatherList = (json['weather'] as List?) ?? const [];
    final weatherObj = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : const <String, dynamic>{};
    final mainObj = (json['main'] as Map<String, dynamic>?) ?? const {};
    final windObj = (json['wind'] as Map<String, dynamic>?) ?? const {};
    final temp = (mainObj['temp'] as num?)?.toDouble() ?? 0.0;

    return HourlyForecastItem(
      dtUtcSeconds: (json['dt'] as num?)?.toInt() ?? 0,
      timezoneOffsetSeconds: timezoneOffsetSeconds,
      tempCelsius: temp,
      feelsLikeCelsius: (mainObj['feels_like'] as num?)?.toDouble() ?? temp,
      conditionId: (weatherObj['id'] as num?)?.toInt() ?? 800,
      conditionMain: (weatherObj['main'] ?? 'Clear').toString(),
      conditionDescription: (weatherObj['description'] ?? '').toString(),
      iconCode: (weatherObj['icon'] ?? '01d').toString(),
      pop: (json['pop'] as num?)?.toDouble() ?? 0.0,
      windSpeedMs: (windObj['speed'] as num?)?.toDouble() ?? 0.0,
      humidity: (mainObj['humidity'] as num?)?.toInt() ?? 0,
    );
  }
}

class DailyForecastItem {
  final DateTime dateLocal;
  final double tempMinCelsius;
  final double tempMaxCelsius;
  final int conditionId;
  final String conditionMain;
  final String conditionDescription;
  final String iconCode;
  final double maxPop;
  final int avgHumidity;
  final double maxWindSpeedMs;

  const DailyForecastItem({
    required this.dateLocal,
    required this.tempMinCelsius,
    required this.tempMaxCelsius,
    required this.conditionId,
    required this.conditionMain,
    required this.conditionDescription,
    required this.iconCode,
    required this.maxPop,
    required this.avgHumidity,
    required this.maxWindSpeedMs,
  });
}

class WeatherBundle {
  final CurrentWeather current;
  final List<HourlyForecastItem> hourly;
  final List<DailyForecastItem> daily;
  final DateTime fetchedAt;

  const WeatherBundle({
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
  });
}

class SavedCity {
  final String name;
  final String countryCode;
  final double? lat;
  final double? lon;

  const SavedCity({
    required this.name,
    this.countryCode = '',
    this.lat,
    this.lon,
  });

  String get key => '${name.trim().toLowerCase()}_${countryCode.trim().toLowerCase()}';

  String get label =>
      countryCode.isNotEmpty ? '$name, $countryCode' : name;

  Map<String, dynamic> toJson() => {
        'name': name,
        'countryCode': countryCode,
        'lat': lat,
        'lon': lon,
      };

  factory SavedCity.fromJson(Map<String, dynamic> json) {
    return SavedCity(
      name: (json['name'] ?? '').toString(),
      countryCode: (json['countryCode'] ?? '').toString(),
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
    );
  }
}

