import 'dart:math' as math;
import 'package:flutter/material.dart';

class HatPainter extends CustomPainter {
  final String? hatId;
  final double bounceOffset;

  HatPainter({this.hatId, this.bounceOffset = 0});

  @override
  void paint(Canvas canvas, Size size) {
    if (hatId == null || hatId == 'none') return;
    final cx = size.width / 2;
    final r = math.min(size.width, size.height) * 0.38;
    final topY = size.height / 2 + bounceOffset - r * 1.35;

    switch (hatId) {
      case 'cap':
        _drawCap(canvas, cx, topY, r);
      case 'crown':
        _drawCrown(canvas, cx, topY, r);
      case 'wizard':
        _drawWizard(canvas, cx, topY, r);
      case 'samurai':
        _drawSamurai(canvas, cx, topY, r);
      case 'halo':
        _drawHalo(canvas, cx, topY, r);
    }
  }

  void _drawCap(Canvas canvas, double cx, double topY, double r) {
    final paint = Paint()..color = const Color(0xFFE53935);
    final brimPaint = Paint()..color = const Color(0xFFC62828);
    final capR = r * 0.4;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, topY + 4), width: capR * 2.2, height: capR * 1.4),
      math.pi, math.pi, true, paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + capR * 0.3, topY + 4), width: capR * 2.6, height: capR * 0.3),
      brimPaint,
    );
    canvas.drawCircle(Offset(cx, topY - capR * 0.3), capR * 0.12, Paint()..color = Colors.white);
  }

  void _drawCrown(Canvas canvas, double cx, double topY, double r) {
    final crownW = r * 0.7;
    final crownH = r * 0.45;
    final paint = Paint()..color = const Color(0xFFFFD54F);
    final path = Path()
      ..moveTo(cx - crownW / 2, topY + crownH * 0.3)
      ..lineTo(cx - crownW * 0.3, topY - crownH * 0.2)
      ..lineTo(cx - crownW * 0.1, topY + crownH * 0.1)
      ..lineTo(cx, topY - crownH * 0.4)
      ..lineTo(cx + crownW * 0.1, topY + crownH * 0.1)
      ..lineTo(cx + crownW * 0.3, topY - crownH * 0.2)
      ..lineTo(cx + crownW / 2, topY + crownH * 0.3)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFA000)..style = PaintingStyle.stroke..strokeWidth = 1.5);
    final gemPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawCircle(Offset(cx, topY - crownH * 0.15), r * 0.04, gemPaint);
  }

  void _drawWizard(Canvas canvas, double cx, double topY, double r) {
    final hatH = r * 0.8;
    final hatW = r * 0.5;
    final paint = Paint()..color = const Color(0xFF5C6BC0);
    final path = Path()
      ..moveTo(cx - hatW / 2, topY + 6)
      ..lineTo(cx, topY - hatH)
      ..lineTo(cx + hatW / 2, topY + 6)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(cx, topY - hatH + 4), r * 0.05, Paint()..color = const Color(0xFFFFD54F));
    final brimPaint = Paint()..color = const Color(0xFF3949AB);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, topY + 6), width: hatW * 1.5, height: r * 0.12),
      brimPaint,
    );
  }

  void _drawSamurai(Canvas canvas, double cx, double topY, double r) {
    final paint = Paint()..color = const Color(0xFF37474F);
    final hornPaint = Paint()..color = const Color(0xFFFFD54F);
    final w = r * 0.7;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, topY + 4), width: w * 2, height: r * 0.6),
      math.pi, math.pi, true, paint,
    );
    // Horns
    final leftHorn = Path()
      ..moveTo(cx - w * 0.5, topY)
      ..lineTo(cx - w * 0.8, topY - r * 0.5)
      ..lineTo(cx - w * 0.3, topY);
    canvas.drawPath(leftHorn, hornPaint);
    final rightHorn = Path()
      ..moveTo(cx + w * 0.5, topY)
      ..lineTo(cx + w * 0.8, topY - r * 0.5)
      ..lineTo(cx + w * 0.3, topY);
    canvas.drawPath(rightHorn, hornPaint);
  }

  void _drawHalo(Canvas canvas, double cx, double topY, double r) {
    final haloPaint = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, topY - r * 0.1), width: r * 0.6, height: r * 0.15),
      haloPaint,
    );
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, topY - r * 0.1), width: r * 0.65, height: r * 0.18),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant HatPainter old) => old.hatId != hatId || old.bounceOffset != bounceOffset;
}
