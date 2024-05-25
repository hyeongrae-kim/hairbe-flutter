import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'common/router/route_provider.dart';
import 'firebase_options.dart' as prod;
import 'firebase_options_dev.dart' as dev;
import 'generated/l10n.dart';

/// Todo: 2.0.10 modify fcm init
/// 기본적인 notificatnion 설정
Future<void> initializeNotification() async {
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

    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    String releaseVersion = androidInfo.version.release;
    final int dotIndex = releaseVersion.indexOf('.');
    int androidVersion = 13;

    if (dotIndex == -1) {
      androidVersion = int.parse(releaseVersion);
    } else {
      androidVersion = int.parse(releaseVersion.substring(0, dotIndex));
    }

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

  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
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
  await Firebase.initializeApp(
    name: Env.instance.getType() == BuildType.dev ? "hairbe_dev" : "hairbe_prod",
    options: currentPlatform,
  );

  FirebaseMessaging messaging = FirebaseMessaging.instance;


  /// Fcm init
  await initializeNotification();

  /// firebase crashlytics
  if (Env.instance.getType() == BuildType.prod) {
    // Pass all uncaught "fatal" errors from the framework to Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  runApp(
    const ProviderScope(
      child: _App(),
    ),
  );
}

class _App extends ConsumerWidget {
  const _App({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    String deviceLnCode = Platform.localeName.split('_')[0];

    return MaterialApp.router(
      title: 'HairBe',
      theme: ThemeData(
        fontFamily: 'NotoSans',
      ),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        return Locale(
          deviceLnCode,
        );
      },
    );
  }
}
