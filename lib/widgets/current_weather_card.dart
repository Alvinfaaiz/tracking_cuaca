import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/utils/weather_formatters.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';
import 'package:tracking_cuaca/widgets/weather_icon.dart';

/// Hero Glassmorphism card showing current weather summary:
/// City & country, local date/time, main temperature, condition, feels like,
/// today's min/max range, favorite toggle, and sunrise/sunset.
class CurrentWeatherCard extends StatelessWidget {
  final CurrentWeather weather;
  final TemperatureUnit unit;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.unit,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cityLabel = weather.countryCode.isNotEmpty
        ? '${weather.cityName}, ${weather.countryCode}'
        : weather.cityName;

    return GlassContainer(
      padding: const EdgeInsets.all(24),
      borderRadius: 28,
      opacity: 0.16,
      borderOpacity: 0.25,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: City, local date/time, favorite button
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            cityLabel,
                            style: textTheme.headlineMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          WeatherFormatters.formatLocalDateTime(
                            weather.localDateTime,
                          ),
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            WeatherFormatters.formatUtcOffset(
                              weather.timezoneOffsetSeconds,
                            ),
                            style: textTheme.labelMedium?.copyWith(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: isFavorite
                    ? 'Hapus dari kota favorit'
                    : 'Simpan ke kota favorit',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onToggleFavorite,
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: isFavorite
                            ? const Color(0xFFFDE047).withValues(alpha: 0.20)
                            : Colors.white.withValues(alpha: 0.12),
                        border: Border.all(
                          color: isFavorite
                              ? const Color(0xFFFDE047).withValues(alpha: 0.55)
                              : Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: isFavorite
                            ? const Color(0xFFFDE047)
                            : Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Main Temperature & Vector Weather Icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      WeatherFormatters.formatTemp(
                        weather.tempCelsius,
                        unit,
                        showUnit: true,
                      ),
                      style: textTheme.displayLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      WeatherFormatters.capitalizeWords(
                        weather.conditionDescription,
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              WeatherIcon(
                conditionId: weather.conditionId,
                isNight: weather.isNight,
                size: 92,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Feels Like & Min/Max Pills
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoPill(
                icon: Icons.thermostat_rounded,
                label:
                    'Terasa seperti ${WeatherFormatters.formatTemp(weather.feelsLikeCelsius, unit, showUnit: true)}',
              ),
              _InfoPill(
                icon: Icons.swap_vert_rounded,
                label:
                    'Min ${WeatherFormatters.formatTemp(weather.tempMinCelsius, unit)}  •  Maks ${WeatherFormatters.formatTemp(weather.tempMaxCelsius, unit)}',
              ),
            ],
          ),

          if (weather.sunriseUtcSeconds > 0 && weather.sunsetUtcSeconds > 0) ...[
            const SizedBox(height: 20),
            Divider(color: Colors.white.withValues(alpha: 0.14), height: 1),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SunTimeItem(
                  icon: Icons.wb_twilight_rounded,
                  label: 'Terbit',
                  time: WeatherFormatters.formatHourMinute(weather.localSunrise),
                ),
                _SunTimeItem(
                  icon: Icons.nights_stay_rounded,
                  label: 'Terbenam',
                  time: WeatherFormatters.formatHourMinute(weather.localSunset),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.85)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SunTimeItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;

  const _SunTimeItem({
    required this.icon,
    required this.label,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: const Color(0xFFFDE68A)),
        const SizedBox(width: 8),
        Text(
          '$label ',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.70),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          time,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

