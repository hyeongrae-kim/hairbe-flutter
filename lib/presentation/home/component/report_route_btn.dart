import 'dart:ui';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/two_button_dialog.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';
import 'package:intl/intl.dart';

class ReportRouteButton extends ConsumerStatefulWidget {
  const ReportRouteButton({super.key});

  @override
  ConsumerState<ReportRouteButton> createState() => _ReportRouteButtonState();
}

class _ReportRouteButtonState extends ConsumerState<ReportRouteButton> {
  bool _onTap = false;

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.sizeOf(context).width;
    final double buttonW = screenW - HbSize.screenHorizontalPad.size * 2;
    final double buttonH = buttonW * 6 / 7;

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
      onTapDown: (details) {
        setState(() {
          _onTap = true;
        });
      },
      onTapUp: (details) {
        setState(() {
          _onTap = false;
        });
      },
      onTapCancel: () {
        setState(() {
          _onTap = false;
        });
      },
      child: Container(
        width: buttonW,
        height: buttonH,
        decoration: BoxDecoration(
          borderRadius: HbRound.borderRadiusXl,
          boxShadow: [
            // BoxShadow(
            //   color: HbColor.deepDarkGrey.withOpacity(0.5),
            //   blurRadius: 6.0,
            //   spreadRadius: 0.0,
            //   offset: const Offset(0, 7),
            // ),
          ],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: HbRound.borderRadiusXl,
              child: Image.asset('asset/img/home_report_button1.webp'),
            ),
            Positioned(
                bottom: 0,
                child: ClipRRect(
                    borderRadius: BorderRadius.only(bottomLeft: HbRound.radiusXl, bottomRight: HbRound.radiusXl),
                    child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 1.25,
                          sigmaY: 5,
                        ),
                        child: Container(
                          width: buttonW,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(bottomLeft: HbRound.radiusXl, bottomRight: HbRound.radiusXl),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.25),
                                const Color(0xFF747474).withOpacity(0.25),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child:  Padding(
                            padding: EdgeInsets.only(left: HbSize.screenHorizontalPad.size, right: HbSize.screenHorizontalPad.size, bottom: HbSize.screenHorizontalPad.size, top: 10.0),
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
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.0,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    Container(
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
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )))),
            if (_onTap)
              Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: HbRound.borderRadiusXl,
                      color: Colors.black.withOpacity(0.15),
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
}
