import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/utils/weather_formatters.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';
import 'package:tracking_cuaca/widgets/weather_icon.dart';

/// Horizontal scrollable glass panel for 24-hour (3-hour interval) forecast.
class HourlyForecastSection extends StatelessWidget {
  final List<HourlyForecastItem> items;
  final TemperatureUnit unit;

  const HourlyForecastSection({
    super.key,
    required this.items,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return GlassContainer(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 18,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 8),
              Text(
                'Prakiraan Per Jam',
                style: textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final isFirst = index == 0;
                final popPercent = (item.pop * 100).round();

                return Container(
                  width: 84,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white.withValues(alpha: isFirst ? 0.22 : 0.10),
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: isFirst ? 0.36 : 0.16,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        WeatherFormatters.formatHourMinute(item.localDateTime),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.90),
                          fontSize: 12.5,
                          fontWeight:
                              isFirst ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      WeatherIcon(
                        conditionId: item.conditionId,
                        isNight: item.isNight,
                        size: 34,
                      ),
                      if (popPercent >= 10)
                        Text(
                          '$popPercent%',
                          style: const TextStyle(
                            color: Color(0xFF7DD3FC),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else
                        const SizedBox(height: 14),
                      Text(
                        WeatherFormatters.formatTemp(item.tempCelsius, unit),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

