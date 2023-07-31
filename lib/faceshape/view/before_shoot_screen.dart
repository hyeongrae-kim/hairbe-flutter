import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:permission_handler/permission_handler.dart';

class BeforeShootScreen extends StatefulWidget {
  const BeforeShootScreen({Key? key}) : super(key: key);

  @override
  State<BeforeShootScreen> createState() => _BeforeShootScreenState();
}

class _BeforeShootScreenState extends State<BeforeShootScreen> {
  final barHeight = 68.0;

  @override
  Widget build(BuildContext context) {
    /// GA log
    logScreenView("BeforeShootScreen");

    final screenW = MediaQuery.of(context).size.width;

    return DefaultLayout(
      appbar: renderAppBar(),
      backgroundColor: Colors.white,
      child: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    const Text(
                      '촬영 전 체크리스트',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 24,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22.0),
                        child: Stack(
                          children: [
                            Image.asset(
                              'asset/img/example.JPG',
                              height: MediaQuery.of(context).size.height * 0.35,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    checklistItem(screenW, '정면을 바라봐주세요.'),
                    const SizedBox(height: 24),
                    checklistItem(screenW, '앞머리는 옆으로 넘겨주세요.'),
                    const SizedBox(height: 24),
                    checklistItem(screenW, '마스크, 모자, 안경은 벗어주세요.'),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () async {
                  var checkStatus = await Permission.camera.status;

                  if (checkStatus.isDenied) {
                    await [Permission.camera].request();
                    bool isCameraAccepted = await Permission.camera.isGranted;
                    if (isCameraAccepted) {
                      moveNextPage();
                    } else {
                      showCameraAllowDialog();
                    }
                  } else if (checkStatus.isPermanentlyDenied) {
                    showCameraAllowDialog();
                  } else {
                    moveNextPage();
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CustomTextButton(
                    buttonName: '사진 촬영',
                    buttonColor: PRIMARY_BLUE,
                    leftIconData: Icons.camera_alt_outlined,
                    iconSize: 28,
                    fontSize: 17,
                    iconColor: PRIMARY_RED,
                    width: screenW,
                    height: barHeight,
                    fontColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void moveNextPage() async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const CameraScreen();
        },
      ),
    );
  }

  Widget checklistItem(double screenW, String text) {
    return Center(
      child: SizedBox(
        width: screenW-100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // SizedBox(width: padding),
            const Icon(
              Icons.check_rounded,
              color: PRIMARY_GREEN,
              size: 24.0,
            ),
            const SizedBox(width: 18.0),
            Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 17.0,
              ),
            )
          ],
        ),
      ),
    );
  }

  AppBar renderAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: false,
      title: const Align(
        alignment: Alignment.centerRight,
        child: Text(
          '1/3',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 17,
          ),
        ),
      ),
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(
          Icons.arrow_back_ios_outlined,
          color: Colors.black,
        ),
      ),
    );
  }

  void showCameraAllowDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.0),
          ),
          child: SizedBox(
            height: 200,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Center(
                    child: Text(
                      '사진 촬영을 위해\n접근 권한을 허용해주세요.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              color: LIGHT_GREY,
                              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22.0)),
                            ),
                            child: const Center(
                                child: Text(
                              '취소',
                            )),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            AppSettings.openAppSettings();
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              color: PRIMARY_BLUE,
                              borderRadius: BorderRadius.only(bottomRight: Radius.circular(22.0)),
                            ),
                            child: const Center(
                              child: Text(
                                '설정',
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
