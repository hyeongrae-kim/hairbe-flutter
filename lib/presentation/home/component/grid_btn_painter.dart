import 'package:flutter/material.dart';

class GridBtnPainter extends CustomPainter {
  final double borderRadius;

  GridBtnPainter({
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3F3F3)
      ..strokeWidth = 1.0;

    // Calculate the start position for the lines
    const double startX = 0;
    const double startY = 0;

    final double endX = size.width;
    final double endY = size.height;

    final double horizontalGap = (endY - startY - borderRadius * 2) / 7;
    final double verticalGap = (endX - startX - borderRadius * 2) / 7;

    // Draw horizontal lines
    for (int i = 0; i < 8; i++) {
      final double y = i * horizontalGap;
      canvas.drawLine(Offset(0, y + borderRadius), Offset(size.width, y + borderRadius), paint);
    }

    // Draw vertical lines
    for (int i = 0; i < 8; i++) {
      final double x = i * verticalGap;
      canvas.drawLine(Offset(x + borderRadius, 0), Offset(x + borderRadius, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
