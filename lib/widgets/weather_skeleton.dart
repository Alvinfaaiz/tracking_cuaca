import 'package:flutter/material.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';

/// Smooth pulsing glassmorphism skeleton loader shown while fetching weather data.
class WeatherSkeleton extends StatefulWidget {
  const WeatherSkeleton({super.key});

  @override
  State<WeatherSkeleton> createState() => _WeatherSkeletonState();
}

class _WeatherSkeletonState extends State<WeatherSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.09 + (_controller.value * 0.11);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero skeleton card
            GlassContainer(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _bar(width: 170, height: 24, alpha: alpha),
                          const SizedBox(height: 10),
                          _bar(width: 130, height: 14, alpha: alpha),
                        ],
                      ),
                      _circle(size: 40, alpha: alpha),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _bar(width: 140, height: 64, alpha: alpha, radius: 16),
                          const SizedBox(height: 12),
                          _bar(width: 160, height: 16, alpha: alpha),
                        ],
                      ),
                      _circle(size: 82, alpha: alpha),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _bar(width: 110, height: 28, alpha: alpha, radius: 20),
                      const SizedBox(width: 10),
                      _bar(width: 110, height: 28, alpha: alpha, radius: 20),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Hourly skeleton row
            GlassContainer(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(width: 140, height: 16, alpha: alpha),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      4,
                      (_) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _bar(
                            width: double.infinity,
                            height: 92,
                            alpha: alpha,
                            radius: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Metrics skeleton grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.5,
              children: List.generate(
                6,
                (_) => GlassContainer(
                  padding: const EdgeInsets.all(16),
                  borderRadius: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _bar(width: 85, height: 12, alpha: alpha),
                      _bar(width: 72, height: 24, alpha: alpha),
                      _bar(width: 100, height: 12, alpha: alpha),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _bar({
    required double width,
    required double height,
    required double alpha,
    double radius = 10,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _circle({required double size, required double alpha}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }
}

