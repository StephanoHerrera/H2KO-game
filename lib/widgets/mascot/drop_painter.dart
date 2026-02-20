import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:h2ko_game/data/models/mascot_visual_state.dart';

class DropPainter extends CustomPainter {
  final MascotMood mood;
  final double bounceOffset;
  final int powerLevel;
  final bool hasGoldenDrop;
  final String skinId;

  DropPainter({
    required this.mood,
    this.bounceOffset = 0,
    this.powerLevel = 1,
    this.hasGoldenDrop = false,
    this.skinId = 'default_blue',
  });

  static const Map<String, List<Color>> skinColors = {
    'default_blue': [Color(0xFF4FC3F7), Color(0xFF0288D1)],
    'emerald': [Color(0xFF69F0AE), Color(0xFF00C853)],
    'coral': [Color(0xFFFF8A80), Color(0xFFD32F2F)],
    'lavender': [Color(0xFFCE93D8), Color(0xFF7B1FA2)],
    'sunset': [Color(0xFFFFAB40), Color(0xFFE65100)],
    'galaxy': [Color(0xFF7C4DFF), Color(0xFF304FFE)],
    'golden': [Color(0xFFFFD54F), Color(0xFFFFA000)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + bounceOffset;
    final r = math.min(size.width, size.height) * 0.38;
    _drawDropShadow(canvas, cx, cy + r * 0.15, r);
    _drawDropBody(canvas, cx, cy, r);
    _drawHighlight(canvas, cx, cy, r);
    _drawFace(canvas, cx, cy, r);
  }

  void _drawDropShadow(Canvas canvas, double cx, double cy, double r) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.9), width: r * 1.4, height: r * 0.3),
      paint,
    );
  }

  void _drawDropBody(Canvas canvas, double cx, double cy, double r) {
    final path = _dropPath(cx, cy, r);
    final colors = (hasGoldenDrop ? skinColors['golden'] : skinColors[skinId]) ?? skinColors['default_blue']!;
    final gradient = RadialGradient(
      center: const Alignment(-0.3, -0.4),
      radius: 1.0,
      colors: colors,
    );
    final bodyPaint = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawPath(path, bodyPaint);

    if (powerLevel >= 2) {
      final glowPaint = Paint()
        ..color = colors[0].withValues(alpha: 0.15 + (powerLevel - 2) * 0.08)
        ..maskFilter = MaskFilter.blur(BlurStyle.outer, 6.0 + powerLevel * 2);
      canvas.drawPath(path, glowPaint);
    }

    if (hasGoldenDrop) {
      final borderPaint = Paint()
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawPath(path, borderPaint);
    }
  }

  Path _dropPath(double cx, double cy, double r) {
    final path = Path();
    final topY = cy - r * 1.35;
    final bodyY = cy + r * 0.15;
    path.moveTo(cx, topY);
    path.cubicTo(cx - r * 0.15, topY + r * 0.3, cx - r * 1.1, bodyY - r * 0.5, cx - r, bodyY);
    path.arcToPoint(Offset(cx + r, bodyY), radius: Radius.circular(r), clockwise: false);
    path.cubicTo(cx + r * 1.1, bodyY - r * 0.5, cx + r * 0.15, topY + r * 0.3, cx, topY);
    path.close();
    return path;
  }

  void _drawHighlight(Canvas canvas, double cx, double cy, double r) {
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - r * 0.25, cy - r * 0.35), width: r * 0.35, height: r * 0.55),
      highlightPaint,
    );
    canvas.drawCircle(Offset(cx - r * 0.3, cy - r * 0.55), r * 0.08, Paint()..color = Colors.white.withValues(alpha: 0.6));
  }

  void _drawFace(Canvas canvas, double cx, double cy, double r) {
    final faceY = cy + r * 0.05;
    switch (mood) {
      case MascotMood.happy: _drawHappyFace(canvas, cx, faceY, r);
      case MascotMood.neutral: _drawNeutralFace(canvas, cx, faceY, r);
      case MascotMood.worried: _drawWorriedFace(canvas, cx, faceY, r);
      case MascotMood.sad: _drawSadFace(canvas, cx, faceY, r);
      case MascotMood.celebrating: _drawCelebratingFace(canvas, cx, faceY, r);
      case MascotMood.sleeping: _drawSleepingFace(canvas, cx, faceY, r);
    }
  }

  void _drawHappyFace(Canvas canvas, double cx, double cy, double r) {
    final eyePaint = Paint()..color = const Color(0xFF1A237E);
    canvas.drawCircle(Offset(cx - r * 0.22, cy - r * 0.12), r * 0.09, eyePaint);
    canvas.drawCircle(Offset(cx + r * 0.22, cy - r * 0.12), r * 0.09, eyePaint);
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx - r * 0.20, cy - r * 0.15), r * 0.09 * 0.35, shinePaint);
    canvas.drawCircle(Offset(cx + r * 0.24, cy - r * 0.15), r * 0.09 * 0.35, shinePaint);
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.04..strokeCap = StrokeCap.round;
    final mouthPath = Path()
      ..moveTo(cx - r * 0.18, cy + r * 0.08)
      ..quadraticBezierTo(cx, cy + r * 0.25, cx + r * 0.18, cy + r * 0.08);
    canvas.drawPath(mouthPath, mouthPaint);
    final blushPaint = Paint()..color = Colors.pink.withValues(alpha: 0.15);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - r * 0.32, cy + r * 0.05), width: r * 0.16, height: r * 0.08), blushPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + r * 0.32, cy + r * 0.05), width: r * 0.16, height: r * 0.08), blushPaint);
  }

  void _drawNeutralFace(Canvas canvas, double cx, double cy, double r) {
    final eyePaint = Paint()..color = const Color(0xFF1A237E);
    canvas.drawCircle(Offset(cx - r * 0.22, cy - r * 0.12), r * 0.08, eyePaint);
    canvas.drawCircle(Offset(cx + r * 0.22, cy - r * 0.12), r * 0.08, eyePaint);
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx - r * 0.20, cy - r * 0.14), r * 0.08 * 0.35, shinePaint);
    canvas.drawCircle(Offset(cx + r * 0.24, cy - r * 0.14), r * 0.08 * 0.35, shinePaint);
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.035..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - r * 0.12, cy + r * 0.1), Offset(cx + r * 0.12, cy + r * 0.1), mouthPaint);
  }

  void _drawWorriedFace(Canvas canvas, double cx, double cy, double r) {
    final eyePaint = Paint()..color = const Color(0xFF1A237E);
    canvas.drawCircle(Offset(cx - r * 0.22, cy - r * 0.1), r * 0.08, eyePaint);
    canvas.drawCircle(Offset(cx + r * 0.22, cy - r * 0.1), r * 0.08, eyePaint);
    final browPaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.03..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - r * 0.32, cy - r * 0.24), Offset(cx - r * 0.14, cy - r * 0.2), browPaint);
    canvas.drawLine(Offset(cx + r * 0.32, cy - r * 0.24), Offset(cx + r * 0.14, cy - r * 0.2), browPaint);
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.035..strokeCap = StrokeCap.round;
    final mouthPath = Path()
      ..moveTo(cx - r * 0.14, cy + r * 0.12)
      ..quadraticBezierTo(cx - r * 0.05, cy + r * 0.08, cx, cy + r * 0.12)
      ..quadraticBezierTo(cx + r * 0.05, cy + r * 0.16, cx + r * 0.14, cy + r * 0.12);
    canvas.drawPath(mouthPath, mouthPaint);
  }

  void _drawSadFace(Canvas canvas, double cx, double cy, double r) {
    final eyePaint = Paint()..color = const Color(0xFF1A237E);
    canvas.drawCircle(Offset(cx - r * 0.22, cy - r * 0.08), r * 0.07, eyePaint);
    canvas.drawCircle(Offset(cx + r * 0.22, cy - r * 0.08), r * 0.07, eyePaint);
    final browPaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.03..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - r * 0.14, cy - r * 0.2), Offset(cx - r * 0.32, cy - r * 0.16), browPaint);
    canvas.drawLine(Offset(cx + r * 0.14, cy - r * 0.2), Offset(cx + r * 0.32, cy - r * 0.16), browPaint);
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.035..strokeCap = StrokeCap.round;
    final mouthPath = Path()
      ..moveTo(cx - r * 0.15, cy + r * 0.16)
      ..quadraticBezierTo(cx, cy + r * 0.06, cx + r * 0.15, cy + r * 0.16);
    canvas.drawPath(mouthPath, mouthPaint);
    final tearPaint = Paint()..color = const Color(0xFF81D4FA);
    final tearPath = Path()
      ..moveTo(cx + r * 0.32, cy - r * 0.04)
      ..quadraticBezierTo(cx + r * 0.36, cy + r * 0.06, cx + r * 0.32, cy + r * 0.1)
      ..quadraticBezierTo(cx + r * 0.28, cy + r * 0.06, cx + r * 0.32, cy - r * 0.04);
    canvas.drawPath(tearPath, tearPaint);
  }

  void _drawCelebratingFace(Canvas canvas, double cx, double cy, double r) {
    _drawStar(canvas, Offset(cx - r * 0.22, cy - r * 0.12), r * 0.1, const Color(0xFFFFD54F));
    _drawStar(canvas, Offset(cx + r * 0.22, cy - r * 0.12), r * 0.1, const Color(0xFFFFD54F));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.12), width: r * 0.3, height: r * 0.2),
      Paint()..color = const Color(0xFF1A237E),
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.18), width: r * 0.18, height: r * 0.12),
      0, math.pi, true, Paint()..color = const Color(0xFFEF5350),
    );
    final blushPaint = Paint()..color = Colors.pink.withValues(alpha: 0.2);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - r * 0.35, cy + r * 0.05), width: r * 0.16, height: r * 0.08), blushPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + r * 0.35, cy + r * 0.05), width: r * 0.16, height: r * 0.08), blushPaint);
  }

  void _drawSleepingFace(Canvas canvas, double cx, double cy, double r) {
    final eyePaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.04..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCenter(center: Offset(cx - r * 0.22, cy - r * 0.1), width: r * 0.18, height: r * 0.1), 0, math.pi, false, eyePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(cx + r * 0.22, cy - r * 0.1), width: r * 0.18, height: r * 0.1), 0, math.pi, false, eyePaint);
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A237E)..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.03..strokeCap = StrokeCap.round;
    final mouthPath = Path()
      ..moveTo(cx - r * 0.08, cy + r * 0.1)
      ..quadraticBezierTo(cx, cy + r * 0.14, cx + r * 0.08, cy + r * 0.1);
    canvas.drawPath(mouthPath, mouthPaint);
    final blushPaint = Paint()..color = Colors.pink.withValues(alpha: 0.12);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - r * 0.32, cy + r * 0.03), width: r * 0.14, height: r * 0.07), blushPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + r * 0.32, cy + r * 0.03), width: r * 0.14, height: r * 0.07), blushPaint);
  }

  void _drawStar(Canvas canvas, Offset center, double size, Color color) {
    final paint = Paint()..color = color;
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final radius = i.isEven ? 1.0 : 0.4;
      final angle = (i * math.pi / 5) - math.pi / 2;
      final x = center.dx + math.cos(angle) * size * radius;
      final y = center.dy + math.sin(angle) * size * radius;
      if (i == 0) { path.moveTo(x, y); } else { path.lineTo(x, y); }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant DropPainter oldDelegate) =>
      oldDelegate.mood != mood || oldDelegate.bounceOffset != bounceOffset ||
      oldDelegate.powerLevel != powerLevel || oldDelegate.hasGoldenDrop != hasGoldenDrop ||
      oldDelegate.skinId != skinId;
}
