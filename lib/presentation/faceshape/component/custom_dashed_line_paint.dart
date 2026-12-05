import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';

CustomPaint customDashedLinePaint(double screenW) {
  return CustomPaint(
    painter: DottedLinePainter(screenW: screenW),
  );
}

class DottedLinePainter extends CustomPainter {
  final double screenW;

  const DottedLinePainter({
    required this.screenW,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paintLightLine = Paint()
      ..strokeWidth = 2.0
      ..color = DARK_GREY;

    _drawDashedLine(canvas, const Offset(0, 0), Offset(screenW, 0), paintLightLine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const int dashWidth = 4;
    const int dashSpace = 4;

    // Get normalized distance vector
    var dx = p2.dx - p1.dx;
    var dy = p2.dy - p1.dy;
    final magnitude = sqrt(dx * dx + dy * dy);
    final steps = magnitude ~/ (dashWidth + dashSpace);
    dx = dx / magnitude;
    dy = dy / magnitude;
    var startX = p1.dx;
    var startY = p1.dy;

    for (int i = 0; i < steps; i++) {
      canvas.drawLine(Offset(startX, startY), Offset(startX + dx * dashWidth, startY + dy * dashWidth), paint);
      startX += dx * (dashWidth + dashSpace);
      startY += dy * (dashWidth + dashSpace);
    }
  }
}