import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/utils/weather_formatters.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';
import 'package:tracking_cuaca/widgets/weather_icon.dart';

/// 5-day weather forecast glass panel with proportional min/max temperature range bars.
class DailyForecastSection extends StatelessWidget {
  final List<DailyForecastItem> items;
  final DateTime cityLocalNow;
  final TemperatureUnit unit;

  const DailyForecastSection({
    super.key,
    required this.items,
    required this.cityLocalNow,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    final globalMin = items
        .map((e) => e.tempMinCelsius)
        .reduce((a, b) => a < b ? a : b);
    final globalMax = items
        .map((e) => e.tempMaxCelsius)
        .reduce((a, b) => a > b ? a : b);
    final totalSpan = (globalMax - globalMin).abs() < 0.5
        ? 1.0
        : (globalMax - globalMin);

    return GlassContainer(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 17,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 8),
              Text(
                'Prakiraan 5 Hari',
                style: textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < items.length; i++) ...[
            _DailyRow(
              item: items[i],
              dayLabel: WeatherFormatters.formatDailyLabel(
                items[i].dateLocal,
                cityLocalNow,
              ),
              unit: unit,
              startFraction:
                  ((items[i].tempMinCelsius - globalMin) / totalSpan)
                      .clamp(0.0, 1.0),
              endFraction: ((items[i].tempMaxCelsius - globalMin) / totalSpan)
                  .clamp(0.0, 1.0),
            ),
            if (i < items.length - 1)
              Divider(
                height: 1,
                color: Colors.white.withValues(alpha: 0.12),
              ),
          ],
        ],
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  final DailyForecastItem item;
  final String dayLabel;
  final TemperatureUnit unit;
  final double startFraction;
  final double endFraction;

  const _DailyRow({
    required this.item,
    required this.dayLabel,
    required this.unit,
    required this.startFraction,
    required this.endFraction,
  });

  @override
  Widget build(BuildContext context) {
    final popPercent = (item.maxPop * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              dayLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          WeatherIcon(
            conditionId: item.conditionId,
            isNight: false,
            size: 28,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 38,
            child: popPercent >= 10
                ? Text(
                    '$popPercent%',
                    style: const TextStyle(
                      color: Color(0xFF7DD3FC),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          SizedBox(
            width: 34,
            child: Text(
              WeatherFormatters.formatTemp(item.tempMinCelsius, unit),
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.70),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final barWidth = constraints.maxWidth;
                final left = barWidth * startFraction;
                final width =
                    ((endFraction - startFraction) * barWidth).clamp(10.0, barWidth);

                return Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: left.clamp(0.0, (barWidth - width).clamp(0.0, barWidth)),
                        width: width,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF38BDF8),
                                Color(0xFFFBBF24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 34,
            child: Text(
              WeatherFormatters.formatTemp(item.tempMaxCelsius, unit),
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

