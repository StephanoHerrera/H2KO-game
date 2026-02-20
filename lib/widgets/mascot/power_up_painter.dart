import 'dart:math' as math;
import 'package:flutter/material.dart';

class WaterRipplePainter extends CustomPainter {
  final double phase;
  WaterRipplePainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final bottom = size.height * 0.72;
    for (int i = 0; i < 3; i++) {
      final progress = ((phase + i * 0.33) % 1.0);
      final opacity = (1.0 - progress) * 0.3;
      final radius = 20.0 + progress * size.width * 0.3;
      final paint = Paint()
        ..color = const Color(0xFF4FC3F7).withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, bottom), width: radius * 2, height: radius * 0.4),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WaterRipplePainter old) => old.phase != phase;
}

class WaterCrownPainter extends CustomPainter {
  final double shimmer;
  WaterCrownPainter({required this.shimmer});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final crownY = size.height * 0.12;
    final crownW = size.width * 0.35;
    final paint = Paint()
      ..color = Color.lerp(const Color(0xFF4FC3F7), const Color(0xFFB3E5FC), shimmer)!;
    final path = Path()
      ..moveTo(cx - crownW / 2, crownY + 14)
      ..lineTo(cx - crownW * 0.35, crownY)
      ..lineTo(cx - crownW * 0.12, crownY + 10)
      ..lineTo(cx, crownY - 6)
      ..lineTo(cx + crownW * 0.12, crownY + 10)
      ..lineTo(cx + crownW * 0.35, crownY)
      ..lineTo(cx + crownW / 2, crownY + 14)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawPath(path, Paint()
      ..color = const Color(0xFF0288D1).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant WaterCrownPainter old) => old.shimmer != shimmer;
}

class GoldenAuraPainter extends CustomPainter {
  final double pulse;
  GoldenAuraPainter({required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.45;
    final baseR = math.min(size.width, size.height) * 0.42;
    final r = baseR + pulse * 6;
    final gradient = RadialGradient(colors: [
      const Color(0xFFFFD54F).withValues(alpha: 0.0),
      const Color(0xFFFFD54F).withValues(alpha: 0.08 + pulse * 0.06),
      const Color(0xFFFFD54F).withValues(alpha: 0.0),
    ], stops: const [0.5, 0.75, 1.0]);
    canvas.drawCircle(Offset(cx, cy), r, Paint()
      ..shader = gradient.createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));
  }

  @override
  bool shouldRepaint(covariant GoldenAuraPainter old) => old.pulse != pulse;
}

class SparklePainter extends CustomPainter {
  final double phase;
  final int seed;
  SparklePainter({required this.phase, this.seed = 42});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    final cx = size.width / 2;
    final cy = size.height * 0.45;
    final area = math.min(size.width, size.height) * 0.5;
    for (int i = 0; i < 8; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final dist = area * 0.6 + rng.nextDouble() * area * 0.4;
      final sparklePhase = (phase + i * 0.125) % 1.0;
      final opacity = (math.sin(sparklePhase * math.pi) * 0.8).clamp(0.0, 1.0);
      if (opacity < 0.05) continue;
      final x = cx + math.cos(angle) * dist;
      final y = cy + math.sin(angle) * dist * 0.7;
      final sparkleSize = 3.0 + rng.nextDouble() * 3;
      final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
      final path = Path()
        ..moveTo(x, y - sparkleSize)..lineTo(x + sparkleSize * 0.3, y)
        ..lineTo(x, y + sparkleSize)..lineTo(x - sparkleSize * 0.3, y)..close();
      path.moveTo(x - sparkleSize, y);
      path.lineTo(x, y + sparkleSize * 0.3);
      path.lineTo(x + sparkleSize, y);
      path.lineTo(x, y - sparkleSize * 0.3);
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SparklePainter old) => old.phase != phase;
}

class BadgePainter extends CustomPainter {
  final bool isSunrise;
  final bool isMoon;
  BadgePainter({this.isSunrise = false, this.isMoon = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (isSunrise) _drawSunBadge(canvas, size);
    if (isMoon) _drawMoonBadge(canvas, size);
  }

  void _drawSunBadge(Canvas canvas, Size size) {
    final cx = size.width * 0.85;
    final cy = size.height * 0.28;
    const r = 10.0;
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = const Color(0xFFFFB74D));
    final rayPaint = Paint()..color = const Color(0xFFFFB74D)..strokeWidth = 2..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      canvas.drawLine(
        Offset(cx + math.cos(angle) * (r + 3), cy + math.sin(angle) * (r + 3)),
        Offset(cx + math.cos(angle) * (r + 7), cy + math.sin(angle) * (r + 7)),
        rayPaint,
      );
    }
  }

  void _drawMoonBadge(Canvas canvas, Size size) {
    final cx = size.width * 0.15;
    final cy = size.height * 0.28;
    const r = 10.0;
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(cx + 4, cy - 2), radius: r * 0.8));
    path.fillType = PathFillType.evenOdd;
    canvas.drawPath(path, Paint()..color = const Color(0xFFCE93D8));
  }

  @override
  bool shouldRepaint(covariant BadgePainter old) => old.isSunrise != isSunrise || old.isMoon != isMoon;
}
