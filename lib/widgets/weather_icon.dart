import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Crisp, resolution-independent vector weather icons drawn via CustomPainter.
/// Avoids blurry raster icons or broken network image assets.
class WeatherIcon extends StatelessWidget {
  final int conditionId;
  final bool isNight;
  final double size;

  const WeatherIcon({
    super.key,
    required this.conditionId,
    required this.isNight,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WeatherIconPainter(
          conditionId: conditionId,
          isNight: isNight,
        ),
      ),
    );
  }
}

class _WeatherIconPainter extends CustomPainter {
  final int conditionId;
  final bool isNight;

  const _WeatherIconPainter({
    required this.conditionId,
    required this.isNight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (conditionId >= 200 && conditionId < 300) {
      // Thunderstorm
      _drawCloud(
        canvas,
        Rect.fromLTWH(w * 0.12, h * 0.14, w * 0.76, h * 0.44),
        const Color(0xFFCBD5E1),
        const Color(0xFF64748B),
      );
      _drawLightning(canvas, size);
      _drawRainDrops(canvas, size, count: 2, yOffset: 0.66);
      return;
    }

    if (conditionId >= 300 && conditionId < 600) {
      // Rain / Drizzle
      if (!isNight && conditionId == 500) {
        _drawSun(canvas, Offset(w * 0.68, h * 0.28), w * 0.16);
      }
      _drawCloud(
        canvas,
        Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.76, h * 0.44),
        const Color(0xFFF1F5F9),
        const Color(0xFF94A3B8),
      );
      _drawRainDrops(
        canvas,
        size,
        count: conditionId >= 502 ? 4 : 3,
        yOffset: 0.68,
      );
      return;
    }

    if (conditionId >= 600 && conditionId < 700) {
      // Snow
      _drawCloud(
        canvas,
        Rect.fromLTWH(w * 0.12, h * 0.16, w * 0.76, h * 0.44),
        const Color(0xFFF8FAFC),
        const Color(0xFFCBD5E1),
      );
      _drawSnowFlakes(canvas, size);
      return;
    }

    if (conditionId >= 700 && conditionId < 800) {
      // Mist / Fog / Haze
      _drawCloud(
        canvas,
        Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.38),
        const Color(0xFFE2E8F0),
        const Color(0xFF94A3B8),
      );
      _drawMistLines(canvas, size);
      return;
    }

    if (conditionId == 800) {
      // Clear sky
      if (isNight) {
        _drawMoon(canvas, Offset(w * 0.5, h * 0.5), w * 0.28);
        _drawStars(canvas, size);
      } else {
        _drawSun(canvas, Offset(w * 0.5, h * 0.5), w * 0.23, withRays: true);
      }
      return;
    }

    if (conditionId == 801 || conditionId == 802) {
      // Partly cloudy
      if (isNight) {
        _drawMoon(canvas, Offset(w * 0.66, h * 0.30), w * 0.17);
      } else {
        _drawSun(canvas, Offset(w * 0.66, h * 0.32), w * 0.17, withRays: true);
      }
      _drawCloud(
        canvas,
        Rect.fromLTWH(w * 0.10, h * 0.36, w * 0.74, h * 0.42),
        Colors.white,
        const Color(0xFFCBD5E1),
      );
      return;
    }

    // Overcast / broken clouds (803, 804)
    _drawCloud(
      canvas,
      Rect.fromLTWH(w * 0.22, h * 0.20, w * 0.64, h * 0.36),
      const Color(0xFFCBD5E1),
      const Color(0xFF94A3B8),
    );
    _drawCloud(
      canvas,
      Rect.fromLTWH(w * 0.10, h * 0.36, w * 0.76, h * 0.44),
      Colors.white,
      const Color(0xFFCBD5E1),
    );
  }

  void _drawSun(
    Canvas canvas,
    Offset center,
    double radius, {
    bool withRays = false,
  }) {
    // Soft glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.30)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.6);
    canvas.drawCircle(center, radius * 1.25, glowPaint);

    if (withRays) {
      final rayPaint = Paint()
        ..color = const Color(0xFFFDE047)
        ..strokeWidth = (radius * 0.16).clamp(1.6, 4.0)
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final angle = i * math.pi / 4;
        final start = Offset(
          center.dx + math.cos(angle) * radius * 1.32,
          center.dy + math.sin(angle) * radius * 1.32,
        );
        final end = Offset(
          center.dx + math.cos(angle) * radius * 1.66,
          center.dy + math.sin(angle) * radius * 1.66,
        );
        canvas.drawLine(start, end, rayPaint);
      }
    }

    final sunPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: const [Color(0xFFFEF08A), Color(0xFFF59E0B)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, sunPaint);
  }

  void _drawMoon(Canvas canvas, Offset center, double radius) {
    final glowPaint = Paint()
      ..color = const Color(0xFFA5B4FC).withValues(alpha: 0.28)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.6);
    canvas.drawCircle(center, radius * 1.15, glowPaint);

    final moonPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx + radius * 0.45, center.dy - radius * 0.25),
          radius: radius * 0.85,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, moonPath, cutout);

    final moonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF8FAFC), Color(0xFFC7D2FE)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(crescent, moonPaint);
  }

  void _drawStars(Canvas canvas, Size size) {
    final starPaint = Paint()..color = const Color(0xFFE0E7FF);
    final spots = [
      Offset(size.width * 0.22, size.height * 0.24),
      Offset(size.width * 0.78, size.height * 0.26),
      Offset(size.width * 0.76, size.height * 0.72),
    ];
    for (int i = 0; i < spots.length; i++) {
      canvas.drawCircle(
        spots[i],
        (size.width * (i == 0 ? 0.032 : 0.024)).clamp(1.2, 3.0),
        starPaint,
      );
    }
  }

  void _drawCloud(Canvas canvas, Rect rect, Color topColor, Color bottomColor) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, bottomColor],
      ).createShader(rect);

    final path = Path();
    final baseBottom = rect.bottom;
    final rLeft = rect.height * 0.34;
    final rMid = rect.height * 0.46;
    final rRight = rect.height * 0.30;

    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          rect.left + rLeft * 0.4,
          baseBottom - rLeft * 1.4,
          rect.right - rRight * 0.4,
          baseBottom,
        ),
        Radius.circular(rLeft),
      ),
    );
    path.addOval(
      Rect.fromCircle(
        center: Offset(rect.left + rect.width * 0.28, baseBottom - rLeft),
        radius: rLeft,
      ),
    );
    path.addOval(
      Rect.fromCircle(
        center: Offset(rect.left + rect.width * 0.54, baseBottom - rMid * 1.05),
        radius: rMid,
      ),
    );
    path.addOval(
      Rect.fromCircle(
        center: Offset(rect.right - rect.width * 0.22, baseBottom - rRight),
        radius: rRight,
      ),
    );

    canvas.drawPath(path, paint);
  }

  void _drawRainDrops(
    Canvas canvas,
    Size size, {
    required int count,
    required double yOffset,
  }) {
    final dropPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = (size.width * 0.065).clamp(2.0, 4.5)
      ..strokeCap = StrokeCap.round;

    final startX = size.width * 0.28;
    final spanX = size.width * 0.46;
    final step = count > 1 ? spanX / (count - 1) : 0.0;

    for (int i = 0; i < count; i++) {
      final x = startX + step * i;
      final y = size.height * (yOffset + (i.isOdd ? 0.05 : 0.0));
      canvas.drawLine(
        Offset(x, y),
        Offset(x - size.width * 0.05, y + size.height * 0.14),
        dropPaint,
      );
    }
  }

  void _drawLightning(Canvas canvas, Size size) {
    final boltPaint = Paint()..color = const Color(0xFFFACC15);
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.54, h * 0.52)
      ..lineTo(w * 0.41, h * 0.72)
      ..lineTo(w * 0.51, h * 0.72)
      ..lineTo(w * 0.44, h * 0.90)
      ..lineTo(w * 0.62, h * 0.66)
      ..lineTo(w * 0.52, h * 0.66)
      ..close();
    canvas.drawPath(path, boltPaint);
  }

  void _drawSnowFlakes(Canvas canvas, Size size) {
    final flakePaint = Paint()..color = const Color(0xFFE0F2FE);
    final r = (size.width * 0.045).clamp(1.8, 3.6);
    final spots = [
      Offset(size.width * 0.30, size.height * 0.72),
      Offset(size.width * 0.50, size.height * 0.78),
      Offset(size.width * 0.70, size.height * 0.72),
    ];
    for (final s in spots) {
      canvas.drawCircle(s, r, flakePaint);
    }
  }

  void _drawMistLines(Canvas canvas, Size size) {
    final mistPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = (size.width * 0.055).clamp(1.8, 3.8)
      ..strokeCap = StrokeCap.round;

    final ys = [0.64, 0.75, 0.86];
    for (int i = 0; i < ys.length; i++) {
      final inset = i.isOdd ? 0.22 : 0.16;
      canvas.drawLine(
        Offset(size.width * inset, size.height * ys[i]),
        Offset(size.width * (1 - inset), size.height * ys[i]),
        mistPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherIconPainter oldDelegate) {
    return oldDelegate.conditionId != conditionId ||
        oldDelegate.isNight != isNight;
  }
}

