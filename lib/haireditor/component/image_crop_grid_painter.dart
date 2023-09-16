import 'package:flutter/material.dart';

import '../../common/const/colors.dart';

class ImageCropGridPainter extends CustomPainter {
  final double gridW;
  final double gridH;
  final double posX;
  final double posY;

  ImageCropGridPainter({
    required this.gridW,
    required this.gridH,
    required this.posX,
    required this.posY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint gridLine = Paint()
      ..strokeWidth = 0.5
      ..color = Colors.white;

    canvas.drawLine(Offset(posX + (gridW / 3), posY), Offset(posX + (gridW / 3), posY + gridH), gridLine);
    canvas.drawLine(Offset(posX + gridW / 3 * 2, posY), Offset(posX + gridW / 3 * 2, posY + gridH), gridLine);
    canvas.drawLine(Offset(posX, posY + gridH / 3), Offset(posX + gridW, posY + gridH / 3), gridLine);
    canvas.drawLine(Offset(posX, posY + gridH / 3 * 2), Offset(posX + gridW, posY + gridH / 3 * 2), gridLine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

/// Crop Area 표시하는 Painter
class ImageCropPainter extends CustomPainter {
  final double imageW;
  final double imageH;
  final double gridW;
  final double gridH;
  final double posX;
  final double posY;

  ImageCropPainter({
    required this.imageW,
    required this.imageH,
    required this.gridW,
    required this.gridH,
    required this.posX,
    required this.posY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    List<double> xs = [0, 0, posX + gridW, 0];
    List<double> ys = [0, posY, posY, posY + gridH];
    List<double> ws = [imageW, posX, imageW - (posX + gridW), imageW];
    List<double> hs = [posY, gridH, gridH, imageH - (posY + gridH)];

    double vertexSize = 15.0;
    double vertexWidth = 4.0;

    /// background 불투명도 부분 paint
    Paint background = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.7);
    // ..isAntiAlias = true

    /// crop 영역 흰 라인 paint
    Paint cropAreaLine = Paint()
      ..strokeWidth = 1.0
      ..color = Colors.white;

    /// crop 영역 꼭짓점 paint
    Paint cropAreaVertex = Paint()
      ..strokeWidth = vertexWidth
      ..color = PRIMARY_BLUE;

    /// crop 영역이 아닌 부분 불투명도 처리
    Rect rect1 = Rect.fromLTWH(xs[0], ys[0], ws[0], hs[0]);
    Rect rect2 = Rect.fromLTWH(xs[1], ys[1], ws[1], hs[1]);
    Rect rect3 = Rect.fromLTWH(xs[2], ys[2], ws[2], hs[2]);
    Rect rect4 = Rect.fromLTWH(xs[3], ys[3], ws[3], hs[3]);
    canvas.drawRect(rect1, background);
    canvas.drawRect(rect2, background);
    canvas.drawRect(rect3, background);
    canvas.drawRect(rect4, background);

    /// crop 영역 흰색 라인 그리기
    canvas.drawLine(Offset(posX, posY), Offset(posX + gridW, posY), cropAreaLine);
    canvas.drawLine(Offset(posX + gridW, posY), Offset(posX + gridW, posY + gridH), cropAreaLine);
    canvas.drawLine(Offset(posX, posY + gridH), Offset(posX + gridW, posY + gridH), cropAreaLine);
    canvas.drawLine(Offset(posX, posY), Offset(posX, posY + gridH), cropAreaLine);

    /// crop 영역 모서리 칠하기
    /// topLeft
    canvas.drawLine(Offset(posX, posY), Offset(posX + vertexSize, posY), cropAreaVertex);
    canvas.drawLine(Offset(posX, posY - vertexWidth / 2), Offset(posX, posY + vertexSize), cropAreaVertex);

    /// topRight
    canvas.drawLine(Offset(posX + gridW - vertexSize, posY), Offset(posX + gridW, posY), cropAreaVertex);
    canvas.drawLine(Offset(posX + gridW, posY - vertexWidth / 2), Offset(posX + gridW, posY + vertexSize), cropAreaVertex);

    /// bottomRight
    canvas.drawLine(Offset(posX + gridW, posY + gridH - vertexSize), Offset(posX + gridW, posY + gridH + vertexWidth / 2), cropAreaVertex);
    canvas.drawLine(Offset(posX + gridW - vertexSize, posY + gridH), Offset(posX + gridW, posY + gridH), cropAreaVertex);

    /// bottomLeft
    canvas.drawLine(Offset(posX, posY + gridH - vertexSize), Offset(posX, posY + gridH + vertexWidth / 2), cropAreaVertex);
    canvas.drawLine(Offset(posX, posY + gridH), Offset(posX + vertexSize, posY + gridH), cropAreaVertex);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
