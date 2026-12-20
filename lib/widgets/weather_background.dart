import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/theme/weather_theme.dart';

/// Dynamic weather-adaptive gradient background with ambient glowing orbs
/// so frosted glass panels have rich depth and strong contrast.
class WeatherBackground extends StatelessWidget {
  final WeatherPalette palette;
  final Widget child;

  const WeatherBackground({
    super.key,
    required this.palette,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Primary animated gradient layer
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: palette.gradientColors,
              ),
            ),
          ),
        ),
        // Top-right ambient glowing orb
        Positioned(
          top: -90,
          right: -70,
          child: _AmbientOrb(
            color: palette.orbPrimary.withValues(alpha: 0.32),
            size: 300,
          ),
        ),
        // Bottom-left ambient glowing orb
        Positioned(
          bottom: -110,
          left: -80,
          child: _AmbientOrb(
            color: palette.orbSecondary.withValues(alpha: 0.28),
            size: 340,
          ),
        ),
        // Subtle dark veil to guarantee crisp text contrast over bright weather palettes
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.08),
                  Colors.black.withValues(alpha: 0.22),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final Color color;
  final double size;

  const _AmbientOrb({
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 700),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}

