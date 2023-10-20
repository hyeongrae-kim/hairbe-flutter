import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/faceshape/model/analysis_photo_model.dart';
import 'package:hairbe_front/faceshape/provider/face_analysis_provider.dart';
import 'package:intl/intl.dart' as intl;

enum Direction { top, right, bottom, left }

class AnalysisPhotoDialog extends ConsumerWidget {
  const AnalysisPhotoDialog({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resp = ref.watch(faceAnalysisProvider);
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    final dialogHeight = screenW+80<screenH ? screenW+80 : screenH;

    if (resp is ModelLoading) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.0),
        ),
        child: SizedBox(
          width: screenW,
          height: dialogHeight,
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    } else if (resp is ModelError) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.0),
        ),
        child: SizedBox(
          width: screenW,
          height: dialogHeight,
          child: Center(
            child: Text(resp.message),
          ),
        ),
      );
    }

    resp as Model<AnalysisPhotoModel?>;
    final analysisPhoto = resp.data!;

    const width = 256.0;
    const height = 256.0;
    const horizontalPaddingSize = 54.0;

    logScreenView("FaceAnalysisPhotoScreen");
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22.0),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: SizedBox(
        width: screenW,
        height: dialogHeight,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: Column(
                children: [
                  const SizedBox(height: 16.0),
                  Text(
                    intl.Intl.message('reportPhotoDialogTitle'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22.0),
                        child: SizedBox(
                          width: screenW-horizontalPaddingSize*2,
                          child: Image.network(
                            analysisPhoto.imgPath,
                            fit: BoxFit.fitWidth,
                          ),
                        ),
                      ),
                      customPaint(
                        screenW-horizontalPaddingSize*2,
                        width,
                        height,
                        analysisPhoto.facePoint,
                        analysisPhoto.faceRatio,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                ],
              ),
            ),
            Expanded(child: Container()),
            GestureDetector(
              onTap: (){
                Navigator.of(context).pop();
              },
              child: Container(
                height: 56.0,
                decoration: const BoxDecoration(
                  color: PRIMARY_BLUE,
                  borderRadius: BorderRadius.only(bottomRight: Radius.circular(22.0), bottomLeft: Radius.circular(22.0),),
                ),
                child: Center(
                  child: Text(
                    intl.Intl.message('confirmButton'),
                    style: const TextStyle(
                      fontSize: 17.0,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

CustomPaint customPaint(
  double actualWidth,
  double width,
  double height,
  FacePointModel facePointModel,
  FaceRatioModel faceRatioModel,
) {
  return CustomPaint(
    painter: AnalysisResultPainter(
      facePointModel: facePointModel,
      actualWidth: actualWidth,
      width: width,
      height: height,
      faceRatioModel: faceRatioModel,
    ),
  );
}

class AnalysisResultPainter extends CustomPainter {
  final FacePointModel facePointModel;
  final double actualWidth;
  final double width;
  final double height;
  final FaceRatioModel faceRatioModel;

  const AnalysisResultPainter({
    required this.facePointModel,
    required this.actualWidth,
    required this.width,
    required this.height,
    required this.faceRatioModel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double ratio = actualWidth / width;
    double actualHeight = height * ratio;
    double centerX = actualWidth / 2;
    double centerY = actualHeight / 2;

    double upper_y = facePointModel.upper_y * ratio;
    double middle_y = facePointModel.middle_y * ratio;
    double lower_y = facePointModel.lower_y * ratio;
    double bottom_y = facePointModel.bottom_y * ratio;
    double lib_y = facePointModel.lib_y * ratio;
    double face_left_x = facePointModel.face_left_x * ratio;
    double face_right_x = facePointModel.face_right_x * ratio;
    double eye_x = facePointModel.eye_x * ratio;
    double eye_y = facePointModel.eye_y * ratio;

    int space = 24;
    double minX = face_left_x < space ? 0 : face_left_x - space.toDouble();
    double maxX = face_right_x + space > actualWidth ? actualWidth : face_right_x + space.toDouble();
    double maxY = bottom_y + space > actualHeight ? actualHeight : bottom_y + space.toDouble();

    String templeRatio = '1 : ${faceRatioModel.templeRatio.toStringAsFixed(2)}';
    String philtrumRatio = '1 : ${faceRatioModel.philtrumRatio.toStringAsFixed(2)}';
    String topFaceRatio = faceRatioModel.upperFace.toStringAsFixed(2);
    String midFaceRatio = faceRatioModel.midFace.toStringAsFixed(2);
    String bottomFaceRatio = faceRatioModel.lowerFace.toStringAsFixed(2);
    String faceRatio =
        '${faceRatioModel.faceWidth.toStringAsFixed(2)} : ${faceRatioModel.faceHeight.toStringAsFixed(2)}';

    List<Offset> offsets = [
      Offset(face_left_x, upper_y),
      Offset(eye_x, upper_y),
      Offset(minX, lower_y),
      Offset(minX, lib_y),
      Offset(face_left_x, maxY),
      Offset(face_right_x, maxY),
      Offset(maxX, upper_y),
      Offset(maxX, middle_y),
      Offset(maxX, lower_y),
      Offset(maxX, bottom_y),
    ];
    Paint paintCircle = Paint()..color = Colors.white;
    Paint paintHeavyLine = Paint()
      ..strokeWidth = 1.5
      ..color = Colors.white;
    Paint paintLightLine = Paint()
      ..strokeWidth = 0.5
      ..color = Colors.white;

    /// draw dots
    for (int i = 0; i < offsets.length; i++) {
      if (i == 7 || i == 8) {
        canvas.drawCircle(offsets[i], 2, paintCircle);
      } else {
        canvas.drawCircle(offsets[i], 3.5, paintCircle);
      }
    }

    /// draw heavy weight lines
    canvas.drawLine(offsets[0], offsets[1], paintHeavyLine);
    canvas.drawLine(offsets[2], offsets[3], paintHeavyLine);
    canvas.drawLine(offsets[4], offsets[5], paintHeavyLine);
    canvas.drawLine(offsets[6], offsets[9], paintHeavyLine);

    /// draw light weight dashed lines
    _drawDashedLine(canvas, offsets[0], offsets[4], paintLightLine);
    _drawDashedLine(canvas, offsets[1], Offset(eye_x, eye_y), paintLightLine);
    _drawDashedLine(canvas, offsets[2], offsets[8], paintLightLine);
    _drawDashedLine(canvas, offsets[3], Offset(centerX, lib_y), paintLightLine);
    _drawDashedLine(canvas, offsets[5], Offset(face_right_x, centerY), paintLightLine);
    _drawDashedLine(canvas, Offset(centerX, upper_y), offsets[6], paintLightLine);
    _drawDashedLine(canvas, Offset(centerX, middle_y), offsets[7], paintLightLine);
    _drawDashedLine(canvas, Offset(centerX, bottom_y), offsets[9], paintLightLine);

    /// draw ratio texts
    const textStyle = TextStyle(
      fontWeight: FontWeight.w300,
      fontSize: 10,
      color: Colors.white,
    );
    _drawText(canvas, face_left_x + (eye_x - face_left_x) / 2, upper_y, templeRatio, textStyle, Direction.top);
    _drawText(canvas, minX, lib_y - (lib_y - lower_y) / 2, philtrumRatio, textStyle, Direction.left);
    _drawText(canvas, centerX, maxY, faceRatio, textStyle, Direction.top);
    _drawText(canvas, maxX, middle_y - (middle_y - upper_y) / 2, topFaceRatio, textStyle, Direction.left);
    _drawText(canvas, maxX, lower_y - (lower_y - middle_y) / 2, midFaceRatio, textStyle, Direction.left);
    _drawText(canvas, maxX, bottom_y - (bottom_y - lower_y) / 2, bottomFaceRatio, textStyle, Direction.left);
  }

  void _drawText(Canvas canvas, centerX, centerY, String text, TextStyle style, Direction direction) {
    const textSpace = 5;

    final textSpan = TextSpan(
      text: text,
      style: style,
    );

    final textPainter = TextPainter()
      ..text = textSpan
      ..textDirection = TextDirection.ltr
      ..textAlign = TextAlign.center
      ..layout();

    if (direction == Direction.top) {
      if (centerY - textSpace - textPainter.height < 0) {
        direction = Direction.bottom;
      } else {
        final xPos = centerX - textPainter.width / 2;
        final yPos = centerY - textSpace - textPainter.height;
        final offset = Offset(xPos, yPos);
        textPainter.paint(canvas, offset);
      }
    } else if (direction == Direction.left) {
      if (centerX - textSpace - textPainter.width < 0) {
        direction = Direction.right;
      } else {
        final xPos = (centerX - textSpace - textPainter.width);
        final yPos = (centerY - textPainter.height / 2);
        final offset = Offset(xPos, yPos);
        textPainter.paint(canvas, offset);
      }
    }

    if (direction == Direction.bottom) {
      final xPos = (centerX - textPainter.width / 2);
      final yPos = (centerY + textSpace);
      final offset = Offset(xPos, yPos);
      textPainter.paint(canvas, offset);
    }
    if (direction == Direction.right) {
      final xPos = (centerX + textSpace);
      final yPos = (centerY - textPainter.height / 2);
      final offset = Offset(xPos, yPos);
      textPainter.paint(canvas, offset);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const int dashWidth = 1;
    const int dashSpace = 1;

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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
