import 'package:tracking_cuaca/models/weather_models.dart';

class WeatherFormatters {
  const WeatherFormatters._();

  static const List<String> _daysId = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _shortDaysId = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _monthsId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Converts Celsius to the requested unit.
  static double convertTemp(double celsius, TemperatureUnit unit) {
    if (unit == TemperatureUnit.fahrenheit) {
      return (celsius * 9 / 5) + 32;
    }
    return celsius;
  }

  /// Formats temperature with degree symbol, e.g. `29°` or `29°C`.
  static String formatTemp(
    double celsius,
    TemperatureUnit unit, {
    bool showUnit = false,
  }) {
    final value = convertTemp(celsius, unit).round();
    final suffix = showUnit
        ? (unit == TemperatureUnit.celsius ? '°C' : '°F')
        : '°';
    return '$value$suffix';
  }

  /// Formats local date and time, e.g. `Minggu, 20 Des • 23:30`.
  static String formatLocalDateTime(DateTime localTime) {
    final dayName = _daysId[localTime.weekday - 1];
    final monthName = _monthsId[localTime.month - 1];
    final hh = localTime.hour.toString().padLeft(2, '0');
    final mm = localTime.minute.toString().padLeft(2, '0');
    return '$dayName, ${localTime.day} $monthName • $hh:$mm';
  }

  /// Formats `HH:mm`.
  static String formatHourMinute(DateTime localTime) {
    final hh = localTime.hour.toString().padLeft(2, '0');
    final mm = localTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Formats day label relative to city's local current date.
  static String formatDailyLabel(DateTime forecastDate, DateTime cityNow) {
    final today = DateTime.utc(cityNow.year, cityNow.month, cityNow.day);
    final target =
        DateTime.utc(forecastDate.year, forecastDate.month, forecastDate.day);
    final diffDays = target.difference(today).inDays;

    if (diffDays == 0) return 'Hari Ini';
    if (diffDays == 1) return 'Besok';
    final shortDay = _shortDaysId[forecastDate.weekday - 1];
    final month = _monthsId[forecastDate.month - 1];
    return '$shortDay, ${forecastDate.day} $month';
  }

  /// Formats UTC offset as e.g. `UTC+7` or `UTC-5` or `UTC+5:30`.
  static String formatUtcOffset(int offsetSeconds) {
    final sign = offsetSeconds >= 0 ? '+' : '-';
    final absSec = offsetSeconds.abs();
    final hours = absSec ~/ 3600;
    final mins = (absSec % 3600) ~/ 60;
    if (mins == 0) return 'UTC$sign$hours';
    return 'UTC$sign$hours:${mins.toString().padLeft(2, '0')}';
  }

  /// Formats wind speed in km/h (with m/s option).
  static String formatWindSpeed(double speedMs, TemperatureUnit unit) {
    if (unit == TemperatureUnit.fahrenheit) {
      final mph = speedMs * 2.23694;
      return '${mph.toStringAsFixed(1)} mph';
    }
    final kmh = speedMs * 3.6;
    return '${kmh.toStringAsFixed(1)} km/j';
  }

  /// Converts wind degrees (0-360) to 8-point compass direction in Indonesian.
  static String windDirectionLabel(int degrees) {
    const dirs = [
      'Utara',
      'Timur Laut',
      'Timur',
      'Tenggara',
      'Selatan',
      'Barat Daya',
      'Barat',
      'Barat Laut',
    ];
    final index = (((degrees % 360) + 360) % 360 / 45).round() % 8;
    return dirs[index];
  }

  /// Short compass abbreviation.
  static String windDirectionShort(int degrees) {
    const dirs = ['U', 'TL', 'T', 'TG', 'S', 'BD', 'B', 'BL'];
    final index = (((degrees % 360) + 360) % 360 / 45).round() % 8;
    return dirs[index];
  }

  /// Formats visibility in km or m.
  static String formatVisibility(int meters) {
    if (meters >= 1000) {
      final km = meters / 1000;
      return km == km.roundToDouble()
          ? '${km.round()} km'
          : '${km.toStringAsFixed(1)} km';
    }
    return '$meters m';
  }

  static String visibilityQuality(int meters) {
    if (meters >= 10000) return 'Sangat Jelas';
    if (meters >= 5000) return 'Cukup Jelas';
    if (meters >= 2000) return 'Sedang';
    return 'Terbatas';
  }

  static String humidityDescription(int humidity) {
    if (humidity < 30) return 'Kering';
    if (humidity <= 65) return 'Nyaman';
    if (humidity <= 80) return 'Lembap';
    return 'Sangat Lembap';
  }

  static String pressureDescription(int hPa) {
    if (hPa < 1005) return 'Rendah';
    if (hPa <= 1020) return 'Normal';
    return 'Tinggi';
  }

  static String uvCategory(double? uv) {
    if (uv == null) return 'Tidak tersedia';
    if (uv < 3) return 'Rendah';
    if (uv < 6) return 'Sedang';
    if (uv < 8) return 'Tinggi';
    if (uv < 11) return 'Sangat Tinggi';
    return 'Ekstrem';
  }

  /// Capitalizes first letter of each word in weather description.
  static String capitalizeWords(String input) {
    if (input.trim().isEmpty) return input;
    return input
        .trim()
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}

