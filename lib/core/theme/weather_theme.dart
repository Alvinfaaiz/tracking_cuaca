import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tracking_cuaca/models/weather_models.dart';

/// Atmospheric palette for dynamic weather-adaptive backgrounds.
class WeatherPalette {
  final List<Color> gradientColors;
  final Color orbPrimary;
  final Color orbSecondary;
  final Color accentColor;
  final String moodLabel;

  const WeatherPalette({
    required this.gradientColors,
    required this.orbPrimary,
    required this.orbSecondary,
    required this.accentColor,
    required this.moodLabel,
  });

  /// Default deep twilight glass backdrop when no weather is loaded yet.
  static const WeatherPalette defaultAtmosphere = WeatherPalette(
    gradientColors: [
      Color(0xFF0B132B),
      Color(0xFF1C2541),
      Color(0xFF3A506B),
    ],
    orbPrimary: Color(0xFF5BC0BE),
    orbSecondary: Color(0xFF6366F1),
    accentColor: Color(0xFF7DD3FC),
    moodLabel: 'Atmosfer',
  );

  static WeatherPalette fromWeather(CurrentWeather? weather) {
    if (weather == null) return defaultAtmosphere;

    final id = weather.conditionId;
    final isNight = weather.isNight;
    final localHour = weather.localDateTime.hour;

    // Thunderstorm (200-232)
    if (id >= 200 && id < 300) {
      return const WeatherPalette(
        gradientColors: [
          Color(0xFF0F1020),
          Color(0xFF1F1D36),
          Color(0xFF3B2F63),
        ],
        orbPrimary: Color(0xFFF59E0B),
        orbSecondary: Color(0xFF818CF8),
        accentColor: Color(0xFFFBBF24),
        moodLabel: 'Badai Petir',
      );
    }

    // Drizzle & Rain (300-531)
    if (id >= 300 && id < 600) {
      return isNight
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF0A1120),
                Color(0xFF16243B),
                Color(0xFF233B59),
              ],
              orbPrimary: Color(0xFF38BDF8),
              orbSecondary: Color(0xFF6366F1),
              accentColor: Color(0xFF7DD3FC),
              moodLabel: 'Hujan Malam',
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFF162A42),
                Color(0xFF244361),
                Color(0xFF396182),
              ],
              orbPrimary: Color(0xFF38BDF8),
              orbSecondary: Color(0xFF60A5FA),
              accentColor: Color(0xFFBAE6FD),
              moodLabel: 'Hujan',
            );
    }

    // Snow (600-622)
    if (id >= 600 && id < 700) {
      return const WeatherPalette(
        gradientColors: [
          Color(0xFF1B2B44),
          Color(0xFF2E496E),
          Color(0xFF4A6B8F),
        ],
        orbPrimary: Color(0xFFBAE6FD),
        orbSecondary: Color(0xFFE0F2FE),
        accentColor: Color(0xFFE0F2FE),
        moodLabel: 'Salju',
      );
    }

    // Atmosphere: Mist, Fog, Haze (700-781)
    if (id >= 700 && id < 800) {
      return const WeatherPalette(
        gradientColors: [
          Color(0xFF1E293B),
          Color(0xFF334155),
          Color(0xFF475569),
        ],
        orbPrimary: Color(0xFF94A3B8),
        orbSecondary: Color(0xFFCBD5E1),
        accentColor: Color(0xFFE2E8F0),
        moodLabel: 'Berkabut',
      );
    }

    // Clear (800)
    if (id == 800) {
      if (isNight) {
        return const WeatherPalette(
          gradientColors: [
            Color(0xFF070B1E),
            Color(0xFF121C3D),
            Color(0xFF22305C),
          ],
          orbPrimary: Color(0xFF818CF8),
          orbSecondary: Color(0xFF38BDF8),
          accentColor: Color(0xFFA5B4FC),
          moodLabel: 'Malam Cerah',
        );
      }
      // Golden hour / sunset (16:00 - 18:59)
      if (localHour >= 16 && localHour <= 18) {
        return const WeatherPalette(
          gradientColors: [
            Color(0xFF1F1B4D),
            Color(0xFF6B2D5C),
            Color(0xFFC85A53),
          ],
          orbPrimary: Color(0xFFFB923C),
          orbSecondary: Color(0xFFF472B6),
          accentColor: Color(0xFFFDE68A),
          moodLabel: 'Senja Cerah',
        );
      }
      // Bright daytime sky with rich contrast for white glass typography
      return const WeatherPalette(
        gradientColors: [
          Color(0xFF0C4A6E),
          Color(0xFF0369A1),
          Color(0xFF0284C7),
        ],
        orbPrimary: Color(0xFFFBBF24),
        orbSecondary: Color(0xFF38BDF8),
        accentColor: Color(0xFFFDE047),
        moodLabel: 'Cerah',
      );
    }

    // Clouds (801-804)
    if (isNight) {
      return const WeatherPalette(
        gradientColors: [
          Color(0xFF0D1321),
          Color(0xFF1D2D44),
          Color(0xFF2F4562),
        ],
        orbPrimary: Color(0xFF64748B),
        orbSecondary: Color(0xFF6366F1),
        accentColor: Color(0xFF93C5FD),
        moodLabel: 'Malam Berawan',
      );
    }
    return const WeatherPalette(
      gradientColors: [
        Color(0xFF1E3A5F),
        Color(0xFF2E5278),
        Color(0xFF476C94),
      ],
      orbPrimary: Color(0xFF7DD3FC),
      orbSecondary: Color(0xFF94A3B8),
      accentColor: Color(0xFFBAE6FD),
      moodLabel: 'Berawan',
    );
  }
}

class WeatherTheme {
  const WeatherTheme._();

  static ThemeData buildTheme() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    final textTheme = baseTextTheme.copyWith(
      // Hero temperature
      displayLarge: baseTextTheme.displayLarge?.copyWith(
        fontSize: 76,
        fontWeight: FontWeight.w800,
        height: 1.0,
        letterSpacing: -2.5,
        color: Colors.white,
      ),
      // City title
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: Colors.white,
      ),
      // Section headers
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.1,
        color: Colors.white,
      ),
      // Card primary metric values
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: Colors.white,
      ),
      // Body & descriptions
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: Colors.white.withValues(alpha: 0.88),
      ),
      // Subtle metric labels
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.3,
        color: Colors.white.withValues(alpha: 0.72),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF7DD3FC),
        secondary: Color(0xFFA5B4FC),
        surface: Color(0xFF0F172A),
      ),
      scaffoldBackgroundColor: const Color(0xFF0B132B),
    );
  }
}

