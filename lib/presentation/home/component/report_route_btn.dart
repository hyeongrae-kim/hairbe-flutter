import 'dart:async';
import 'dart:math';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hairbe_front/common/component/two_button_dialog.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/presentation/util/camera_and_photo_utils.dart';
import 'package:hairbe_front/presentation/home/component/grid_btn_painter.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/user/provider/user_provider.dart';
import 'package:intl/intl.dart';

class ReportRouteButton extends ConsumerStatefulWidget {
  final double buttonW;
  final double buttonH;

  const ReportRouteButton({
    required this.buttonW,
    required this.buttonH,
    super.key,
  });

  @override
  ConsumerState<ReportRouteButton> createState() => _ReportRouteButtonState();
}

class _ReportRouteButtonState extends ConsumerState<ReportRouteButton> {
  List<Point<double>> facePoints = [];
  List<int> _randIndexes = [];
  Timer? _timer;
  double imageWidth = 0;
  double imageHeight = 0;

  @override
  void initState() {
    super.initState();
    getFaceLandmarks();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final bool granted = await ref.read(cameraAndPhotoUtilsProvider).processCameraPermission();
        if (!granted) {
          if (context.mounted) {
            showDialog(
                context: context,
                builder: (context) {
                  return HbPermissionDialog(purpose: '사진 촬영을 위해\n카메라 권한을 허가해주세요', openSettings: () async => AppSettings.openAppSettings());
                });
          }
        } else {
          moveReportCameraPage();
        }
      },
      child: Container(
        width: widget.buttonW,
        height: widget.buttonH,
        decoration: BoxDecoration(
          borderRadius: HbRound.borderRadiusXl,
          gradient: const LinearGradient(
            colors: [Color(0xFFBE8E8D), Color(0xFFC79997)],
          ),
          boxShadow: [
            BoxShadow(
              color: HbColor.deepDarkGrey.withOpacity(0.5),
              blurRadius: 6.0,
              spreadRadius: 0.0,
              offset: const Offset(1.5, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: GridBtnPainter(borderRadius: 24))),
            Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Image.asset(
                  'asset/img/home_report_button1.webp',
                  height: widget.buttonH * 0.9,
                  fit: BoxFit.fitHeight,
                )),
            if (facePoints.isNotEmpty && imageWidth != 0 && imageHeight != 0)
              Positioned(
                bottom: 0,
                top: widget.buttonH*0.1,
                left: (widget.buttonW - imageWidth) / 2,
                right: (widget.buttonW - imageWidth) / 2,
                child: CustomPaint(
                  painter: FacePointsPainter(facePoints: facePoints, randomIndexes: _randIndexes),

                ),
              ),
            Positioned(
                bottom: 0,
                child: Container(
                  width: widget.buttonW,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(bottomLeft: HbRound.radiusXl, bottomRight: HbRound.radiusXl),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        HbColor.deepDarkGrey.withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: HbSize.screenHorizontalPad.size,
                        right: HbSize.screenHorizontalPad.size,
                        bottom: HbSize.screenHorizontalPad.size,
                        top: 10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '얼굴형 분석하기',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 20.0,
                          ),
                        ),
                        const SizedBox(height: 3.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Text(
                                '사진을 촬영하고,\n나의 얼굴형을 분석해보세요.',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: HbRound.borderRadiusXl,
                                  color: const Color(0xFF747474).withOpacity(0.7),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
                                  child: Text(
                                    '사용해보기',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void moveReportCameraPage() {
    final bool initUser = ref.read(userInitProvider);
    if (initUser) {
      showTwoButtonDialog(
        context,
        Intl.message('reportInitDialogTitle'),
        Intl.message('yesButton'),
        () {
          ref.read(userInitProvider.notifier).update((state) => false);
          context.pop();
          context.push('/camera/$CAMERA_TYPE_REPORT');
        },
      );
    } else {
      context.push('/camera/$CAMERA_TYPE_REPORT');
    }
  }

  Future<void> getFaceLandmarks() async {
    try {
      final file = await ref.read(cameraAndPhotoUtilsProvider).assetToFile('asset/img/home_report_button1.webp', 'home_report', 'webp');
      final Size size = ref.read(cameraAndPhotoUtilsProvider).getFileImageSize(file);
      final double height = widget.buttonH * 0.9;
      final double ratio = height / size.height;
      setState(() {
        imageHeight = height;
        imageWidth = size.width * ratio;
      });

      final options = FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableLandmarks: true,
        enableContours: true,
      );
      final faceDetector = FaceDetector(options: options);
      final List<Face> faces = await faceDetector.processImage(InputImage.fromFile(file));
      faceDetector.close();
      List<Point<double>> points = [];

      for (final landmark in faces[0].landmarks.values.toList()) {
        if (landmark != null) points.add(Point(landmark.position.x * ratio, landmark.position.y * ratio));
      }
      for (final contour in faces[0].contours.values.toList()) {
        if (contour != null) points.addAll(contour.points.map((e) => Point(e.x * ratio, e.y * ratio)).toList());
      }
      setState(() {
        facePoints = points;
      });
      if (facePoints.isNotEmpty) _startTimer();
    } catch (e) {
      return;
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 3000), (timer) {
      _updateRandomIndex();
      setState(() {});
    });
  }

  void _updateRandomIndex() {
    final random = Random();
    final List<int> temp = [];
    for (int i = 0; i < 10; i++) {
      int randomIndex = random.nextInt(facePoints.length);
      temp.add(randomIndex);
    }
    _randIndexes = temp;
  }
}

class FacePointsPainter extends CustomPainter {
  final List<Point<double>> facePoints;
  final List<int> randomIndexes;

  FacePointsPainter({
    required this.facePoints,
    required this.randomIndexes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3F3F3).withOpacity(0.7)
      ..style = PaintingStyle.fill;

    for (int index in randomIndexes) {
      if (index < facePoints.length) {
        canvas.drawCircle(Offset(facePoints[index].x, facePoints[index].y), 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
