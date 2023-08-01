import 'dart:io';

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
import 'package:hairbe_front/common/view/root_tab.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:store_redirect/store_redirect.dart';
import 'package:yaml/yaml.dart';
import 'firebase_options.dart';

///  background message 처리
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  await Firebase.initializeApp();

  // print("백그라운드 메시지 처리.. ${message.notification!.body!}");
}

/// 기본적인 notificatnion 설정
void initializeNotification() async {
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  /// 런타임 시 FCM 자동 초기화 다시 사용 설정
  await FirebaseMessaging.instance.setAutoInitEnabled(true);

  if (Platform.isAndroid) {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
            'high_importance_channel', 'high_importance_notification',
            importance: Importance.max));

    await flutterLocalNotificationsPlugin
        .initialize(const InitializationSettings(
      android: AndroidInitializationSettings("@mipmap/ic_launcher"),
    ));
  } else if (Platform.isIOS) {
    /// IOS일 경우 알림 허가를 받아야함.
    FirebaseMessaging messaging = FirebaseMessaging.instance;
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

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: false,
    sound: true,
  );
}

void main() async {
  /// Setting BuildType
  Env.newInstance(BuildType.dev);

  WidgetsFlutterBinding.ensureInitialized();

  /// System ui
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp]); // 세로모드만 지원
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.white,
  ));

  /// Firebase Init
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// Fcm init
  initializeNotification();

  /// firebase crashlytics
  // Pass all uncaught "fatal" errors from the framework to Crashlytics
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };


  await getMinAppVersion();
  getCurrentAppVersion();

  /// Check version and show Update Dialog when app version is lower than minimum version
  runApp(_App());
}

Future<void> getMinAppVersion() async {
  final remoteConfig = FirebaseRemoteConfig.instance;

  /// 가져오기 간격을 최솟값으로 설정. 상시적으로 새로고침
  await remoteConfig.setConfigSettings(RemoteConfigSettings(
    fetchTimeout: const Duration(minutes: 1),
    minimumFetchInterval: const Duration(hours: 6),
  ));

  await remoteConfig.fetchAndActivate();

  String minAppVersion = remoteConfig.getString('min_version');
  // String latestAppVersion = remoteConfig.getString('latest_version');
}

getCurrentAppVersion() {
  rootBundle.loadString("pubspec.yaml").then((yamlValue) {
    var yaml = loadYaml(yamlValue);
    final version = yaml['version'];
  });
}

void showForceUpdateDialog(bool forceUpdate, BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (context) {
      return WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: Text(forceUpdate ? '업데이트가 필요' : '새로운 버전 출시'),
          content: Text(forceUpdate
              ? '중요한 변경으로 인해 업데이트를 해야만 앱을 이용할 수 있어요.'
              : '업데이트를 하고 새로운 기능을 만나보세요.'),
          actions: [
            if (!forceUpdate)
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('나중에'),
              ),
            TextButton(
                onPressed: () async {
                  // Navigator.pop(context);
                  // 앱 업데이트
                  StoreRedirect.redirect(
                    androidAppId: 'com.atowner.hairbe',
                    iOSAppId: 'com.atowner.hairbe',
                  );
                },
                child: const Text('업데이트'))
          ],
        ),
      );
    },
  );
}

class _App extends StatelessWidget {
  _App({Key? key}) : super(key: key);

  /// GA setting
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'HairBe',
        theme: ThemeData(
          fontFamily: 'NotoSans',
        ),
        debugShowCheckedModeBanner: false,
        navigatorObservers: [
          FirebaseAnalyticsObserver(analytics: analytics),
        ],
        home: const RootTab(),
      ),
    );
  }
}
