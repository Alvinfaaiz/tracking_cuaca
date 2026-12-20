import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/errors/weather_exception.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';
import 'package:tracking_cuaca/widgets/weather_icon.dart';

/// Shown when no city has been searched yet or when automatic geolocation was denied.
class EmptyStateView extends StatelessWidget {
  final String? noticeMessage;
  final ValueChanged<String> onSelectCity;
  final VoidCallback onUseCurrentLocation;
  final bool isLocating;

  const EmptyStateView({
    super.key,
    this.noticeMessage,
    required this.onSelectCity,
    required this.onUseCurrentLocation,
    this.isLocating = false,
  });

  static const List<String> _popularCities = [
    'Jakarta',
    'Bandung',
    'Surabaya',
    'Yogyakarta',
    'Denpasar',
    'Tokyo',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const WeatherIcon(conditionId: 801, isNight: false, size: 78),
          const SizedBox(height: 18),
          Text(
            'Pantau Cuaca Secara Real-Time',
            style: textTheme.headlineMedium?.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            noticeMessage ??
                'Cari nama kota di atas atau aktifkan deteksi lokasi otomatis untuk melihat prakiraan cuaca lengkap.',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: isLocating ? null : onUseCurrentLocation,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
              ),
            ),
            icon: isLocating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.my_location_rounded, size: 18),
            label: Text(
              isLocating ? 'Mendeteksi Lokasi...' : 'Gunakan Lokasi Saya',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Atau pilih kota populer',
            style: textTheme.labelMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _popularCities
                .map(
                  (city) => ActionChip(
                    onPressed: () => onSelectCity(city),
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.20),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    label: Text(
                      city,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

/// Clear, actionable glassmorphism error state with retry CTA.
class ErrorStateView extends StatelessWidget {
  final WeatherException error;
  final VoidCallback onRetry;
  final VoidCallback? onUseLocation;

  const ErrorStateView({
    super.key,
    required this.error,
    required this.onRetry,
    this.onUseLocation,
  });

  IconData _iconForError(WeatherErrorType type) {
    switch (type) {
      case WeatherErrorType.network:
        return Icons.wifi_off_rounded;
      case WeatherErrorType.timeout:
        return Icons.hourglass_disabled_rounded;
      case WeatherErrorType.cityNotFound:
        return Icons.location_searching_rounded;
      case WeatherErrorType.rateLimited:
        return Icons.speed_rounded;
      case WeatherErrorType.unauthorized:
        return Icons.key_off_rounded;
      case WeatherErrorType.locationDenied:
      case WeatherErrorType.locationDisabled:
        return Icons.location_off_rounded;
      case WeatherErrorType.server:
        return Icons.cloud_off_rounded;
      case WeatherErrorType.unknown:
        return Icons.error_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFCA5A5).withValues(alpha: 0.16),
              border: Border.all(
                color: const Color(0xFFFCA5A5).withValues(alpha: 0.38),
              ),
            ),
            child: Icon(
              _iconForError(error.type),
              size: 30,
              color: const Color(0xFFFECACA),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            error.title,
            style: textTheme.headlineMedium?.copyWith(fontSize: 21),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            error.message,
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.80),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.24),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'Coba Lagi',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (onUseLocation != null)
                OutlinedButton.icon(
                  onPressed: onUseLocation,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: const Text(
                    'Lokasi Saya',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

