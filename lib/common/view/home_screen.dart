import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/component/two_button_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/core/notification/outbound_route_service.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
import 'package:hairbe_front/presentation/user/user_editor_record_provider.dart';
import 'package:hairbe_front/presentation/user/user_record_screen.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../presentation/editor/view/editor_init_screen.dart';
import '../component/permission_dialog.dart';
import '../const/default_values.dart';
import '../utills/ga_log_event.dart';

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
            try{
              await ref.read(hairEditorProvider.notifier).checkEditorState();
              if(context.mounted) context.push(EditorInitScreen.routeName);
            } catch(e) {
              if(context.mounted) showErrorDialog(context, '에디터 서버에\n문제가 발생하였습니다.');
            }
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
                if (context.mounted) moveReportCameraPage(ref, context);
              } else {
                if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
              }
            } else if (checkStatus.isPermanentlyDenied) {
              if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
            } else {
              if (context.mounted) moveReportCameraPage(ref, context);
            }
          },
          child: menuButton(
            screenW,
            Intl.message('faceReportButton'),
            PRIMARY_RED,
            Icons.face_3_outlined,
          ),
        ),
        const SizedBox(height: 18.0),
        GestureDetector(
          // onTap: () => context.push('/report_history'),
          onTap: () {
            if(ref.read(userEditorRecordProvider).hasValue){
              ref.read(userEditorRecordProvider.notifier).reloadData();
            }
            context.push(UserRecordScreen.routeName);
          },
          child: menuButton(
            screenW,
            Intl.message('faceReportHistoryButton'),
            PRIMARY_BLUE,
            Icons.history_outlined,
          ),
        ),
        const SizedBox(height: 18.0),
        TextButton(
          style: ButtonStyle(
            overlayColor: MaterialStateColor.resolveWith((states) => Colors.black.withOpacity(0.13)),
          ),
          onPressed: () async {
            logButtonClick('KakaoFeedbackButton');
            final Uri url = Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
            if (await canLaunchUrl(url)) {
              launchUrl(
                url,
                mode: LaunchMode.externalApplication,
              );
            } else {
              if (context.mounted) context.push(Uri(path: '/error', queryParameters: {'error_text': Intl.message('errorMsgKakaoTalk')}).toString());
            }
          },
          child: Text(
            Intl.message('reviewButton'),
            style: const TextStyle(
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
                  context.push('/terms');
                },
                child: Text(
                  Intl.message('termsButton'),
                  style: const TextStyle(fontSize: 10.0),
                ),
              ),
              const SizedBox(width: 10.0),
              const Text(
                '|',
                style: TextStyle(fontSize: 10.0),
              ),
              const SizedBox(width: 10.0),
              GestureDetector(
                onTap: () {
                  try {
                    final String language = Platform.localeName.split('_')[0];
                    final String link = language == KOREAN
                        ? 'https://hairbe-privacyagreement.oopy.io/'
                        : 'https://joyous-almandine-6a1.notion.site/HairBe-Privacy-Policy-ea15432043234b038588897b791e32b6?pvs=4';

                    final Uri url = Uri.parse(link);
                    launchUrl(url);
                  } catch (e) {
                    context.push(Uri(path: '/error', queryParameters: {'error_text': Intl.message('errorMsgPrivacy')}).toString());
                  }
                },
                child: Text(
                  Intl.message('privacyButton'),
                  style: const TextStyle(fontSize: 10.0),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  void moveFaceHistoryViewAndFetchData(WidgetRef ref, BuildContext context){

    context.push('/report_history');
  }

  void moveReportCameraPage(WidgetRef ref, BuildContext context) {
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              icon,
              size: 22,
              color: iconColor,
            ),
            const SizedBox(width: 24.0),
            Flexible(
              fit: FlexFit.tight,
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
    'asset/img/man_editor4-1.png',
    'asset/img/man_editor4-2.png',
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
    final double screenH = MediaQuery.of(context).size.height;
    final bool showTabletMode = screenW / screenH >= 0.6 ? true : false;

    return AspectRatio(
      aspectRatio: showTabletMode ? 1 / 1 : 3 / 4,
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
                  fit: BoxFit.fitWidth,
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
                    fit: BoxFit.fitWidth,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        Intl.message('aiHairEditor'),
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 24.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          Intl.message('aiHairEditorDescription'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            fontSize: 15.0,
                          ),
                        ),
                      ),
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
