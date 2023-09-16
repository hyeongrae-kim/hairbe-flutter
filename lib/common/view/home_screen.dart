import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/terms_screen.dart';
import 'package:hairbe_front/haireditor/view/test_screen.dart';
import 'package:hairbe_front/user/provider/user_history_provider.dart';
import 'package:hairbe_front/user/view/review_event_screen.dart';
import 'package:hairbe_front/user/view/user_face_history_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

import '../component/permission_dialog.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 28.0),
      children: [
        const SizedBox(height: 10.0),
        GestureDetector(
          onTap: () async {
            var checkStatus = await Permission.camera.status;

            if (checkStatus.isDenied) {
              await [Permission.camera].request();
              bool isCameraAccepted = await Permission.camera.isGranted;
              if (isCameraAccepted) {
                if (context.mounted) moveCameraPage(context);
              } else {
                if (context.mounted) showPermissionDialog(context, '사진 촬영');
              }
            } else if (checkStatus.isPermanentlyDenied) {
              if (context.mounted) showPermissionDialog(context, '사진 촬영');
            } else {
              if (context.mounted) moveCameraPage(context);
            }
          },
          child: Container(
            width: screenW,
            height: 400,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(22.0)),
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 22.0, left: 22.0, right: 22.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '사진을 촬영하고,\n나의 얼굴형을 분석해보세요',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 17,
                      height: 1.8,
                    ),
                  ),
                  Expanded(
                    child: Center(child: Image.asset('asset/img/main_image.png')),
                  ),
                  const SizedBox(
                    height: 72,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.face_3_outlined,
                          size: 22,
                          color: PRIMARY_RED,
                        ),
                        SizedBox(width: 24.0),
                        Expanded(
                          child: Text(
                            '얼굴형 분석하러 가기',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_right,
                          size: 24,
                          color: DARK_GREY,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18.0),
        GestureDetector(
          onTap: () {
            ref.read(userHistoryProvider.notifier).getUserFaceHistory();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return const UserFaceHistoryScreen();
                },
              ),
            );
          },
          child: menuButton(
            screenW,
            '나의 검사지 확인하기',
            PRIMARY_BLUE,
            Icons.history_outlined,
          ),
        ),
        const SizedBox(height: 18.0),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/editor');
          },
          child: menuButton(
            screenW,
            '헤어 스타일 체험하기',
            PRIMARY_GREEN,
            Icons.content_cut_outlined,
          ),
        ),
        const SizedBox(height: 18.0),
        TextButton(
          style: ButtonStyle(
            overlayColor: MaterialStateColor.resolveWith((states) => Colors.black.withOpacity(0.13)),
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return const ReviewEventScreen();
                },
              ),
            );
          },
          child: const Text(
            '카카오톡을 통해 유저 목소리를 들려주세요!',
            style: TextStyle(
              color: Colors.black,
              fontSize: 12.0,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return const TermsScreen();
                        },
                      ),
                    );
                  },
                  child: const Text(
                    '이용약관',
                    style: TextStyle(fontSize: 10.0),
                  )),
              const SizedBox(width: 10.0),
              const Text(
                '|',
                style: TextStyle(fontSize: 10.0),
              ),
              const SizedBox(width: 10.0),
              GestureDetector(
                onTap: () {
                  try {
                    final Uri _url = Uri.parse('https://hairbe-privacyagreement.oopy.io/');
                    launchUrl(_url);
                  } catch (e) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return const ErrorScreen(errorText: '개인정보 처리방침 페이지에\n에러가 발생했어요.');
                        },
                      ),
                    );
                  }
                },
                child: const Text(
                  '개인정보 처리방침',
                  style: TextStyle(fontSize: 10.0),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () async {
            Directory dir = await getApplicationDocumentsDirectory();
            String path = '${dir.path}/ResultImages';
            bool result  = false;
            if(File('$path/background.png').existsSync()){
              result = true;
            } else{
              result = false;
              return;
            }
            if(context.mounted){
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) {
                    return TestScreen(path: '$path/background.png',);
                  },
                ),
              );
            }
          },
          child: Text('check'),
        ),
        TextButton(
          onPressed: () async {
            Directory dir = await getApplicationDocumentsDirectory();
            String path = '${dir.path}/ResultImages';
            if(File('$path/background.png').existsSync()){
              File('$path/background.png').delete();
            }
            if(context.mounted){
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'SUCCESS',
                    textAlign: TextAlign.center, // 중앙정렬
                    style: TextStyle(color: Colors.white), // 텍스트
                  ),
                  backgroundColor: Colors.teal,
                  duration: Duration(seconds: 1),
                ),
              );
            }
          },
          child: Text('delete'),
        ),
        TextButton(
          onPressed: () async {
            final SharedPreferences prefs = await SharedPreferences.getInstance();
            final tempDir = await getTemporaryDirectory();
            String imgPath = '${tempDir.path}/EditorImages';
            Directory dir = await getApplicationDocumentsDirectory();
            String path = '${dir.path}/ResultImages';
            if(File('$path/background.png').existsSync()){
              File('$path/background.png').delete();
            }
            prefs.remove('img_name');
            prefs.remove('wait_rank');
            prefs.remove('start_time');
            if (Directory(imgPath).existsSync()) {
              await Directory(imgPath).delete(recursive: true);
            }
            if(File('${dir.path}/ResultImages/resultImg.png').existsSync()){
              File('${dir.path}/ResultImages/resultImg.png').delete();
            }

            if(context.mounted){
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'SUCCESS',
                    textAlign: TextAlign.center, // 중앙정렬
                    style: TextStyle(color: Colors.white), // 텍스트
                  ),
                  backgroundColor: Colors.teal,
                  duration: Duration(seconds: 1),
                ),
              );
            }
          },
          child: Text('DELETE ALL'),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  void moveCameraPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const CameraScreen(isReportCamera: true);
        },
      ),
    );
  }

  Widget menuButton(double screenW, String title, Color iconColor, IconData icon) {
    return Container(
      width: screenW,
      height: 72,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(22.0)),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 22,
              color: iconColor,
            ),
            const SizedBox(width: 24.0),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 17,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_right,
              size: 24,
              color: DARK_GREY,
            ),
          ],
        ),
      ),
    );
  }
}
