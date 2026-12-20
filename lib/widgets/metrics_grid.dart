import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/utils/weather_formatters.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';

/// Responsive grid of detailed atmospheric metric glass cards.
class MetricsGrid extends StatelessWidget {
  final CurrentWeather weather;
  final TemperatureUnit unit;

  const MetricsGrid({
    super.key,
    required this.weather,
    required this.unit,
  });

  Color _uvBadgeColor(double? uv) {
    if (uv == null) return Colors.white.withValues(alpha: 0.65);
    if (uv < 3) return const Color(0xFF4ADE80);
    if (uv < 6) return const Color(0xFFFACC15);
    if (uv < 8) return const Color(0xFFFB923C);
    if (uv < 11) return const Color(0xFFF87171);
    return const Color(0xFFC084FC);
  }

  @override
  Widget build(BuildContext context) {
    final uv = weather.uvIndex;

    final cards = <Widget>[
      _MetricCard(
        icon: Icons.water_drop_outlined,
        label: 'KELEMBAPAN',
        value: '${weather.humidity}%',
        subtitle: WeatherFormatters.humidityDescription(weather.humidity),
      ),
      _MetricCard(
        icon: Icons.air_rounded,
        label: 'ANGIN',
        value: WeatherFormatters.formatWindSpeed(weather.windSpeedMs, unit),
        subtitle:
            '${WeatherFormatters.windDirectionLabel(weather.windDeg)} (${WeatherFormatters.windDirectionShort(weather.windDeg)})',
        trailing: Transform.rotate(
          angle: (weather.windDeg * math.pi) / 180,
          child: Icon(
            Icons.navigation_rounded,
            size: 18,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ),
      _MetricCard(
        icon: Icons.speed_rounded,
        label: 'TEKANAN UDARA',
        value: '${weather.pressure} hPa',
        subtitle: WeatherFormatters.pressureDescription(weather.pressure),
      ),
      _MetricCard(
        icon: Icons.visibility_outlined,
        label: 'JARAK PANDANG',
        value: WeatherFormatters.formatVisibility(weather.visibilityMeters),
        subtitle: WeatherFormatters.visibilityQuality(weather.visibilityMeters),
      ),
      _MetricCard(
        icon: Icons.wb_sunny_outlined,
        label: 'INDEKS UV',
        value: uv != null ? uv.toStringAsFixed(1) : '—',
        subtitle: WeatherFormatters.uvCategory(uv),
        subtitleColor: _uvBadgeColor(uv),
      ),
      _MetricCard(
        icon: Icons.cloud_outlined,
        label: 'TUTUPAN AWAN',
        value: '${weather.cloudiness}%',
        subtitle: weather.cloudiness < 25
            ? 'Langit Cerah'
            : weather.cloudiness < 70
                ? 'Sebagian Berawan'
                : 'Mendung Tebal',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 620 ? 3 : 2;
        final aspectRatio = constraints.maxWidth >= 620 ? 1.48 : 1.38;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: aspectRatio,
          children: cards,
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color? subtitleColor;
  final Widget? trailing;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    this.subtitleColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassContainer(
      borderRadius: 22,
      padding: const EdgeInsets.all(16),
      opacity: 0.13,
      enableHover: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: Colors.white.withValues(alpha: 0.72),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: textTheme.titleLarge,
            ),
          ),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              color: subtitleColor ?? Colors.white.withValues(alpha: 0.76),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

