import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/terms_screen.dart';
import 'package:hairbe_front/user/provider/user_history_provider.dart';
import 'package:hairbe_front/user/view/review_event_screen.dart';
import 'package:hairbe_front/user/view/user_face_history_screen.dart';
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

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 28.0),
      children: [
        const SizedBox(height: 10.0),
        GestureDetector(
          onTap: () async {
            var checkStatus = await Permission.notification.status;
            print(checkStatus);
            if(context.mounted) Navigator.pushNamed(context, '/editor');
          },
          child: const EditorNavigateButton(),
        ),
        const SizedBox(height: 18.0),
        GestureDetector(
          onTap: () async {
            var checkStatus = await Permission.camera.status;
            if (checkStatus.isDenied) {
              await [Permission.camera].request();
              bool isCameraAccepted = await Permission.camera.isGranted;
              if (isCameraAccepted) {
                if (context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return const CameraScreen(isReportCamera: true);
                      },
                    ),
                  );
                }
              } else {
                if (context.mounted) showPermissionDialog(context, '사진 촬영');
              }
            } else if (checkStatus.isPermanentlyDenied) {
              if (context.mounted) showPermissionDialog(context, '사진 촬영');
            } else {
              if (context.mounted) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return const CameraScreen(isReportCamera: true);
                    },
                  ),
                );
              }
            }
          },
          child: menuButton(
            screenW,
            '얼굴형 분석하러 가기',
            PRIMARY_RED,
            Icons.face_3_outlined,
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
                    final Uri url = Uri.parse('https://hairbe-privacyagreement.oopy.io/');
                    launchUrl(url);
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
        const SizedBox(height: 32),
      ],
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

class EditorNavigateButton extends StatefulWidget {
  const EditorNavigateButton({Key? key}) : super(key: key);

  @override
  State<EditorNavigateButton> createState() => _EditorNavigateButtonState();
}

class _EditorNavigateButtonState extends State<EditorNavigateButton> with TickerProviderStateMixin {
  late AnimationController _afterImgController = AnimationController(
    duration: const Duration(seconds: 2),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _afterImgAnimation = CurvedAnimation(
    parent: _afterImgController,
    curve: Curves.fastOutSlowIn,
  );

  int _currentIndex = 0;
  final List<String> _imagePaths = [
    'asset/img/home_editor1-1.png',
    'asset/img/home_editor1-2.png',
    'asset/img/home_editor2-1.png',
    'asset/img/home_editor2-2.png',
  ];

  @override
  void initState() {
    super.initState();
    _afterImgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addStatusListener((status) async {
        if (status == AnimationStatus.completed) {
          setState(() {
            _currentIndex = (_currentIndex + 1) % _imagePaths.length;
          });
          if (_currentIndex % 2 != 0) {
            _afterImgController.duration = const Duration(milliseconds: 2200);
          } else {
            _afterImgController.duration = const Duration(milliseconds: 4200);
          }
          _afterImgController.forward(from: 0.0);
        }
      });
    _afterImgController.forward(from: 0.5);
  }

  @override
  void dispose() {
    _afterImgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        width: screenW,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              blurRadius: 6.0,
              spreadRadius: 0.0,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Stack(
          children: [
            SizedBox(
              width: screenW,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: Image.asset(
                  _imagePaths[_currentIndex],
                  fit: BoxFit.fitHeight,
                ),
              ),
            ),
            SizedBox(
              width: screenW,
              child: FadeTransition(
                opacity: _afterImgAnimation,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.0),
                  child: Image.asset(
                    _imagePaths[(_currentIndex + 1) % _imagePaths.length],
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 24.0,
              right: 16.0,
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'AI 헤어 에디터',
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 24.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text(
                        'AI 헤어스타일 체험을 통해,\n나에게 맞는 스타일을 찾아보세요!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                          fontSize: 15.0,
                        ),
                      ),
                      Expanded(child: Container()),
                      const Icon(
                        Icons.navigate_next_rounded,
                        size: 32.0,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24.0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
