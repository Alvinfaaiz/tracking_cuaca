import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/theme/weather_theme.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/state/weather_controller.dart';
import 'package:tracking_cuaca/widgets/current_weather_card.dart';
import 'package:tracking_cuaca/widgets/daily_forecast_section.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';
import 'package:tracking_cuaca/widgets/hourly_forecast_section.dart';
import 'package:tracking_cuaca/widgets/metrics_grid.dart';
import 'package:tracking_cuaca/widgets/search_bar_section.dart';
import 'package:tracking_cuaca/widgets/state_views.dart';
import 'package:tracking_cuaca/widgets/weather_background.dart';
import 'package:tracking_cuaca/widgets/weather_skeleton.dart';

class WeatherHomePage extends StatefulWidget {
  final WeatherController? controller;
  final bool autoInitialize;

  const WeatherHomePage({
    super.key,
    this.controller,
    this.autoInitialize = true,
  });

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  late final WeatherController _controller;
  late final bool _ownsController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? WeatherController();
    if (widget.autoInitialize) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final palette = WeatherPalette.fromWeather(_controller.weather?.current);
        final current = _controller.weather?.current;
        final activeKey = current != null
            ? SavedCity(
                name: current.cityName,
                countryCode: current.countryCode,
              ).key
            : null;

        return Scaffold(
          body: WeatherBackground(
            palette: palette,
            child: SafeArea(
              child: RefreshIndicator(
                color: Colors.white,
                backgroundColor: const Color(0xFF1E293B),
                onRefresh: _controller.refresh,
                child: LayoutBuilder(
                  builder: (context, viewport) {
                    final isDesktop = viewport.maxWidth >= 900;

                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 32 : 18,
                        vertical: isDesktop ? 24 : 16,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 1100,
                            minHeight: viewport.maxHeight - 48,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildTopBrandBar(context, palette),
                              const SizedBox(height: 14),
                              SearchBarSection(
                                textController: _searchController,
                                unit: _controller.unit,
                                suggestions: _controller.suggestions,
                                isSearchingSuggestions:
                                    _controller.isSearchingSuggestions,
                                isLocating: _controller.isLocating,
                                favorites: _controller.favorites,
                                recents: _controller.recents,
                                activeCityKey: activeKey,
                                onQueryChanged: _controller.onSearchQueryChanged,
                                onSubmitCity: _controller.fetchByCity,
                                onSelectSuggestion: (s) =>
                                    _controller.fetchByCoords(s.lat, s.lon),
                                onSelectSavedCity: (city) {
                                  _searchController.text = city.name;
                                  if (city.lat != null && city.lon != null) {
                                    _controller.fetchByCoords(
                                      city.lat!,
                                      city.lon!,
                                    );
                                  } else {
                                    _controller.fetchByCity(city.name);
                                  }
                                },
                                onRemoveFavorite: _controller.removeFavorite,
                                onClearRecents: _controller.clearRecentSearches,
                                onUseLocation: () =>
                                    _controller.fetchByCurrentLocation(),
                                onToggleUnit: _controller.toggleUnit,
                                onClearSuggestions: _controller.clearSuggestions,
                              ),
                              if (_controller.locationNotice != null &&
                                  _controller.status ==
                                      WeatherViewStatus.loaded) ...[
                                const SizedBox(height: 12),
                                _LocationNoticeBanner(
                                  message: _controller.locationNotice!,
                                  onDismiss: _controller.dismissLocationNotice,
                                ),
                              ],
                              const SizedBox(height: 20),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 360),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                child: _buildBodyState(isDesktop),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBrandBar(BuildContext context, WeatherPalette palette) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withValues(alpha: 0.16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.cloud_queue_rounded,
                size: 19,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Tracking Cuaca',
              style: textTheme.titleMedium?.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        if (_controller.status == WeatherViewStatus.loaded)
          Tooltip(
            message: 'Perbarui data cuaca',
            child: IconButton(
              onPressed: _controller.refresh,
              icon: Icon(
                Icons.refresh_rounded,
                color: Colors.white.withValues(alpha: 0.85),
                size: 20,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBodyState(bool isDesktop) {
    switch (_controller.status) {
      case WeatherViewStatus.initial:
      case WeatherViewStatus.loading:
        return const WeatherSkeleton(key: ValueKey('skeleton'));

      case WeatherViewStatus.empty:
        return EmptyStateView(
          key: const ValueKey('empty'),
          noticeMessage: _controller.locationNotice,
          isLocating: _controller.isLocating,
          onSelectCity: (city) {
            _searchController.text = city;
            _controller.fetchByCity(city);
          },
          onUseCurrentLocation: () =>
              _controller.fetchByCurrentLocation(fallbackToEmptyOnDeny: true),
        );

      case WeatherViewStatus.error:
        return ErrorStateView(
          key: ValueKey('error_${_controller.error?.type}'),
          error: _controller.error!,
          onRetry: _controller.retryLastRequest,
          onUseLocation: () => _controller.fetchByCurrentLocation(),
        );

      case WeatherViewStatus.loaded:
        final bundle = _controller.weather!;
        final contentKey = ValueKey(
          'loaded_${bundle.current.cityName}_${bundle.current.dtUtcSeconds}',
        );

        if (isDesktop) {
          return Row(
            key: contentKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CurrentWeatherCard(
                      weather: bundle.current,
                      unit: _controller.unit,
                      isFavorite: _controller.isCurrentFavorite,
                      onToggleFavorite: _controller.toggleCurrentFavorite,
                    ),
                    const SizedBox(height: 18),
                    DailyForecastSection(
                      items: bundle.daily,
                      cityLocalNow: bundle.current.localDateTime,
                      unit: _controller.unit,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HourlyForecastSection(
                      items: bundle.hourly,
                      unit: _controller.unit,
                    ),
                    const SizedBox(height: 18),
                    MetricsGrid(
                      weather: bundle.current,
                      unit: _controller.unit,
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          key: contentKey,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurrentWeatherCard(
              weather: bundle.current,
              unit: _controller.unit,
              isFavorite: _controller.isCurrentFavorite,
              onToggleFavorite: _controller.toggleCurrentFavorite,
            ),
            const SizedBox(height: 18),
            HourlyForecastSection(
              items: bundle.hourly,
              unit: _controller.unit,
            ),
            const SizedBox(height: 18),
            MetricsGrid(
              weather: bundle.current,
              unit: _controller.unit,
            ),
            const SizedBox(height: 18),
            DailyForecastSection(
              items: bundle.daily,
              cityLocalNow: bundle.current.localDateTime,
              unit: _controller.unit,
            ),
          ],
        );
    }
  }
}

class _LocationNoticeBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const _LocationNoticeBanner({
    required this.message,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      opacity: 0.18,
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: Color(0xFFFDE68A),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

