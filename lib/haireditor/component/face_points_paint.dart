import 'dart:math';

import 'package:flutter/material.dart';

CustomPaint facePointsPaint(
  List<Point?> face,
) {
  return CustomPaint(
    painter: FacePointsPainter(
      face: face,
    ),
  );
}

class FacePointsPainter extends CustomPainter {
  final List<Point?> face;

  const FacePointsPainter({
    required this.face,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paintDot = Paint()
      ..strokeWidth = 2.0
      ..color = Colors.white;

    for(final point in face){
      if(point!=null){
        _drawDot(canvas, Offset(point.x.toDouble(), point.y.toDouble()), paintDot, 2.0);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }

  void _drawDot(Canvas canvas, Offset point, Paint paint, double radius){
    canvas.drawCircle(point, radius, paint);
  }
}
