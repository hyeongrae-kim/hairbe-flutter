import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_messages.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/common/view/root_tab.dart';
import 'package:hairbe_front/common/view/server_repair_screen.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/haireditor/view/edit_result_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

import 'firebase_options.dart' as prod;
import 'firebase_options_dev.dart' as dev;
import 'haireditor/view/bang_edit_screen.dart';
import 'haireditor/view/editor_select_screen.dart';

///  background message 처리
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // print('fcm from background: ${message.notification?.title}');
  await Firebase.initializeApp();
  final data = message.data;
  final Directory dir = await getApplicationDocumentsDirectory();
  final SharedPreferences pref = await SharedPreferences.getInstance();
  await pref.reload();

  String? type = data['type'];
  String? title = message.notification?.title;
  if (type == 'editor') {
    String? imgUrl = data['img_url'];
    if (title != null) {
      return;
    }

    if (imgUrl == null) {
      await pref.remove('image_name');
      await pref.remove('image_updated');
      await pref.remove('part');
      return;
    }
    String dirPath = '${dir.path}/ResultImages';
    String imgPath = '${dir.path}/ResultImages/resultImg.png';
    bool saveImg = await downloadAndSaveImg(
      imgUrl: imgUrl,
      dirPath: dirPath,
      imgPath: imgPath,
      isResult: true,
    );

    if (saveImg) {
      pref.setBool('image_updated', true);
    } else {
      /// 이미지 저장 과정에서 에러가 발생한 경우
      /// 일단 사람들이 사용가능하게 만들어놓자
      await pref.remove('image_name');
      await pref.remove('image_updated');
      await pref.remove('part');
    }
  }
}

/// 기본적인 notificatnion 설정
void initializeNotification() async {
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  /// 런타임 시 FCM 자동 초기화 다시 사용 설정
  await messaging.setAutoInitEnabled(true);

  if (Platform.isAndroid) {
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
        const AndroidNotificationChannel('high_importance_channel', 'high_importance_notification', importance: Importance.max));

    await flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings("@mipmap/ic_launcher"),
      ),
    );

    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    int androidVersion = int.parse(androidInfo.version.release);
    if (androidVersion >= 13) {
      /// 안드로이드 버전이 13 이상일 경우 알림 허가를 받아야함.
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: false,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    }
  } else if (Platform.isIOS) {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: false,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: false,
      sound: true,
    );
  }

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
}

/// FirebaseOptions 초기화
Future<FirebaseOptions> _initializeFirebaseOption() async {
  PackageInfo package = await PackageInfo.fromPlatform();
  const String name = "com.atowner.hairbe";
  return switch (package.packageName) {
    name => prod.DefaultFirebaseOptions.currentPlatform,
    "$name.dev" => dev.DefaultFirebaseOptions.currentPlatform,
    _ => throw UnimplementedError(),
  };
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// System ui
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]); // 세로모드만 지원

  /// Firebase Init. option file 세팅
  FirebaseOptions currentPlatform = await _initializeFirebaseOption();
  await Firebase.initializeApp(options: currentPlatform);

  /// Fcm init
  initializeNotification();

  if (Env.instance.getType() == BuildType.prod) {
    /// firebase crashlytics
    // Pass all uncaught "fatal" errors from the framework to Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// App version and Server Check
  var (isForceUpdate, serverRepairMessage) = await checkRemoteConfig();

  /// Check version and show Update Dialog when app version is lower than minimum version
  runApp(
    _App(
      isForceUpdate: isForceUpdate,
      serverRepairMessage: serverRepairMessage,
    ),
  );
}

class _App extends StatelessWidget {
  final bool? isForceUpdate;
  final String serverRepairMessage;

  _App({
    required this.isForceUpdate,
    required this.serverRepairMessage,
    Key? key,
  }) : super(key: key);

  /// GA setting
  final FirebaseAnalytics? analytics = Env.instance.getType() == BuildType.dev ? null : FirebaseAnalytics.instance;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'HairBe',
        theme: ThemeData(
          fontFamily: 'NotoSans',
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: serverRepairMessage == SERVER_SAFE_MSG ? '/' : '/server_repair',
        routes: {
          '/': (context) => RootTab(isForceUpdate: isForceUpdate),
          '/editor': (context) => const EditorSelectScreen(),
          '/server_repair': (context) => ServerRepairScreen(serverMessage: serverRepairMessage),
          '/edit_result': (context) => const EditResultScreen(),
          '/hair_editor': (context) => const BangEditScreen(),
        },
        navigatorObservers: analytics != null
            ? [
                FirebaseAnalyticsObserver(analytics: analytics!),
              ]
            : [],
      ),
    );
  }
}

/// Server 점검 및 App version 확인
Future<(bool?, String)> checkRemoteConfig() async {
  final remoteConfig = FirebaseRemoteConfig.instance;

  /// 가져오기 간격을 최솟값으로 설정. 상시적으로 새로고침
  await remoteConfig.setConfigSettings(RemoteConfigSettings(
    fetchTimeout: const Duration(minutes: 1),
    minimumFetchInterval: const Duration(minutes: 10),
  ));

  await remoteConfig.fetchAndActivate();

  String minAppVersion = Platform.isAndroid ? remoteConfig.getString('min_version') :  remoteConfig.getString('ios_min_version');
  String latestAppVersion = Platform.isAndroid ? remoteConfig.getString('latest_version') : remoteConfig.getString('ios_latest_version');
  String serverRepairMessage = remoteConfig.getString('server_repair');

  if (serverRepairMessage != SERVER_SAFE_MSG) {
    return (null, serverRepairMessage);
  }

  final majorMin = int.parse(minAppVersion[0]);
  final minorMin = int.parse(minAppVersion[2]);
  final patchMin = int.parse(minAppVersion[4]);

  final majorLatest = int.parse(latestAppVersion[0]);
  final minorLatest = int.parse(latestAppVersion[2]);
  // final thirdLatest = int.parse(latestAppVersion[4]);

  String currentVersion = '';
  try {
    var yamlValue = await rootBundle.loadString("pubspec.yaml");
    var yaml = loadYaml(yamlValue);
    currentVersion = yaml['version'];
  } catch (e) {
    return (null, SERVER_SAFE_MSG);
  }

  if (currentVersion.isEmpty) {
    return (null, SERVER_SAFE_MSG);
  }

  final majorCur = int.parse(currentVersion[0]);
  final minorCur = int.parse(currentVersion[2]);
  final patchCur = int.parse(currentVersion[4]);

  /// Force Update 알고리즘
  /// minAppVersion보다 낮으면 무조건 force Update
  /// latestsAppVersion은 x.y.z에서 y부터 다르면 업데이트 알림창 띄우기. z가 달라지는 것은 알림창 띄우지 않음.
  if (majorMin > majorCur || (majorMin >= majorCur && minorMin > minorCur) || (majorMin >= majorCur && minorMin >= minorCur && patchMin > patchCur)) {
    /// Force Update
    return (true, SERVER_SAFE_MSG);
  } else if (majorLatest > majorCur || (majorLatest >= majorCur && minorLatest > minorCur)) {
    /// Update
    return (false, SERVER_SAFE_MSG);
  }

  return (null, SERVER_SAFE_MSG);
}
