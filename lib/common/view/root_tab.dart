import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/home_screen.dart';
import 'package:hairbe_front/faceshape/provider/report_init_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_bald_state_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_process_text_provider.dart';
import 'package:hairbe_front/haireditor/view/edit_result_screen.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;

import '../../faceshape/model/face_from_user_model.dart';
import '../../haireditor/provider/hair_editor_state_provider.dart';
import '../../haireditor/utills/check_editor_state.dart';

class RootTab extends ConsumerStatefulWidget {
  const RootTab({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<RootTab> createState() => _RootTabState();
}

class _RootTabState extends ConsumerState<RootTab> with SingleTickerProviderStateMixin {
  final firstBuildCompleter = Completer<void>();
  late TabController controller;
  int index = 0;

  /// Todo: 2.0.10 modify foreground handler
  Future<void> setupInteractedMessage() async {
    /// Foreground 상태에서 FCM 처리
    FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) async {
        // _handleForegroundMessage(message);
        _handleForegroundEditorCompleteMessage(message);
      },
    );

    /// Terminate 상태에서 앱이 열릴 때 Notification 작용 처리하기
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _movePage(initialMessage);
    }

    /// Background 상태에서 앱이 열릴 때 Notification 작용 처리하기
    // FirebaseMessaging.onMessageOpenedApp.listen(_movePage);
    FirebaseMessaging.onMessageOpenedApp.listen(_moveEditorResultPage);
  }

  void _moveEditorResultPage(RemoteMessage message) async {
    String imageName = message.data['imgName'];
    // context
  }

  void _movePage(RemoteMessage message) async {
    if (message.data['type'] == 'editor') {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.reload();
      bool? updated = pref.getBool(EDITOR_UPDATE_KEY);

      if (updated != null && updated) {
        // Wrap Navigator with SchedulerBinding to wait for rendering state before navigating
        SchedulerBinding.instance.addPostFrameCallback((_) {
          // for (final match in GoRouter.of(context).routerDelegate.currentConfiguration.matches) {
          //   if (match.matchedLocation.toString() == EditResultScreen.routeName) {
          //     return;
          //   }
          // }
          ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
          // context.push(EditResultScreen.routeName);
        });
      }
    }
  }

  Future<void> showPushAlarm(String title, String body) async {
    FlutterLocalNotificationsPlugin localNotification = FlutterLocalNotificationsPlugin();
    const details = NotificationDetails(
      android: AndroidNotificationDetails('high_importance_channel', 'high_importance_notification'),
    );
    await localNotification.show(0, title, body, details);
  }

  void _handleForegroundEditorCompleteMessage(RemoteMessage message) async {
    final data = message.data;
    String? type = data['type'];
    String? status = data['status'];
    String? imgName = data['imgName'];
    String? title = message.notification?.title;
    String? body = message.notification?.body;
    if(imgName==null) return;
    ref.read(editorResultProvider.notifier).fetchDataWhenComplete(imgName);
  }

  void _handleForegroundMessage(RemoteMessage message) async {
    // print('fcm from foreground: ${message.notification?.title}');
    final data = message.data;
    String? type = data['type'];
    String? key = data['key'];
    String? title = message.notification?.title;
    String? body = message.notification?.body;
    if (type == 'editor') {
      if (key == 'Bald_msg') {
        String baldState = ref.read(hairEditorBaldStateProvider);
        if (baldState == BALD_STATE_INIT) {
          return;
        }
        final Directory dir = ref.read(tempDirProvider).requireValue;
        String? imgUrl = data['img_url'];
        String dirPath = '${dir.path}/EditorBaldImages';
        String imgPath = '$dirPath/baldImage.png';
        if (imgUrl == null) {
          /// 서버 전송 에러
          ref.read(hairEditorBaldStateProvider.notifier).update((state) => BALD_STATE_ERROR);
          ref.read(hairEditorBaldRankProvider.notifier).update((state) => null);
          return;
        } else if (imgUrl == '') {
          ref.read(hairEditorBaldStateProvider.notifier).update((state) => BALD_STATE_ERROR_FACE_RECOG);
          ref.read(hairEditorBaldRankProvider.notifier).update((state) => null);
          return;
        }
        bool saveImg = await downloadAndSaveImg(
          imgUrl: imgUrl,
          dirPath: dirPath,
          imgPath: imgPath,
          isResult: false,
        );

        ref.read(hairEditorBaldRankProvider.notifier).update((state) => null);
        if (saveImg) {
          ref.read(hairEditorBaldStateProvider.notifier).update((state) => imgPath);
          ref.read(hairEditorBaldViewProvider.notifier).update((state) => true);
        } else {
          /// 이미지 저장 과정에서 에러가 발생한 경우
          ref.read(hairEditorBaldStateProvider.notifier).update((state) => BALD_STATE_ERROR);
          return;
        }
      } else {
        if (title != null && body != null) {
          /// notification 전송
          if (message.notification == null) {
            return;
          }
          if (Platform.isAndroid) {
            showPushAlarm(title, body);
            return;
          }
        } else {
          /// data 전송
          ref.read(imageProcessTextProvider.notifier).update((state) => IMAGE_PROCESS_SECOND_TEXT);
          final Directory dir = await getApplicationDocumentsDirectory();
          final SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
          await pref.reload();
          String? imgUrl = data['img_url'];
          String dirPath = '${dir.path}/ResultImages';
          String imgPath = '${dir.path}/ResultImages/resultImg.png';
          if (imgUrl == null) {
            // 서버 전송 에러
            ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
            await Future.wait([
              pref.remove(EDITOR_IMAGE_NAME_KEY),
              pref.remove(EDITOR_UPDATE_KEY),
              pref.remove(EDITOR_PART_KEY),
              pref.remove(EDITOR_ESTIMATED_COMPLETION_TIME),
            ]);

            return;
          }
          bool saveImg = await downloadAndSaveImg(
            imgUrl: imgUrl,
            dirPath: dirPath,
            imgPath: imgPath,
            isResult: true,
          );

          if (saveImg) {
            pref.setBool('image_updated', true);
            ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
          } else {
            /// 이미지 저장 과정에서 에러가 발생한 경우
            /// 일단 사람들이 사용가능하게 만들어놓자
            ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
            await Future.wait([
              pref.remove(EDITOR_IMAGE_NAME_KEY),
              pref.remove(EDITOR_UPDATE_KEY),
              pref.remove(EDITOR_PART_KEY),
              pref.remove(EDITOR_ESTIMATED_COMPLETION_TIME),
            ]);
          }
        }
      }
    }
  }

  void reportInit() {
    final bool randBool = math.Random().nextBool();
    Chin randChin = Chin.SQUARE;
    if (randBool) {
      final int index = math.Random().nextInt(3) + 2;
      randChin = Chin.values[index];
    } else {
      final int index = math.Random().nextInt(4);
      randChin = Chin.values[index];
    }
    ref.read(initChin.notifier).update((state) => randChin);
    ref.read(initCheek.notifier).update((state) => randBool);
  }

  void tabListener() {
    setState(() {
      index = controller.index;
    });
  }

  @override
  void initState() {
    super.initState();
    logScreenView('HomeScreen');

    firstBuildCompleter.future.then((_) {
      // 소마 발표용 report 값 자동 설정
      reportInit();
      // FCM Message control 초기화
      setupInteractedMessage();
    });
    // setupInteractedMessage();

    /// Tab bar 컨트롤러 초기화
    controller = TabController(
      length: 1,
      vsync: this,
    );
    controller.addListener(tabListener);
  }

  @override
  void dispose() {
    controller.removeListener(tabListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!firstBuildCompleter.isCompleted) firstBuildCompleter.complete();

    return PopScope(
      canPop: false,
      child: DefaultLayout(
        appbar: renderAppBar(),
        // bottomNavigationBar:
        backgroundColor: const Color(0xFFF3F3F3),
        child: SafeArea(
          top: false,
          child: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            controller: controller,
            children: const [
              HomeScreen(),
            ],
          ),
        ),
      ),
    );
  }

  AppBar renderAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFFF3F3F3),
      centerTitle: false,
      elevation: 0,
      title: const Padding(
        padding: EdgeInsets.only(left: 13.0),
        child: Text(
          'HairBe',
          style: TextStyle(
            fontSize: 24.0,
            fontWeight: FontWeight.w500,
            fontFamily: 'Inder',
          ),
        ),
      ),
      foregroundColor: Colors.black,
    );
  }

  BottomNavigationBar bottomNavigationBar() {
    return BottomNavigationBar(
      selectedItemColor: PRIMARY_BLUE,
      unselectedItemColor: Colors.black,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      type: BottomNavigationBarType.fixed,
      onTap: (int index) {
        controller.animateTo(index);
      },
      currentIndex: index,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outlined),
          label: '프로필',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          label: '미용실',
        ),
      ],
    );
  }
}
