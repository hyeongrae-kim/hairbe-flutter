import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hairbe_front/common/model/update_state_enum.dart';
import 'package:hairbe_front/env/build_config.dart';
import 'package:hairbe_front/env/env.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:hairbe_front/core/firebase/firebase_options.dart' as prod;
import 'package:hairbe_front/core/firebase/firebase_options_dev.dart' as dev;
import 'package:hairbe_front/core/firebase/firebase_options_qa.dart' as qa;
import 'package:purchases_flutter/purchases_flutter.dart';

class InitializeUtil {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]); // 세로모드만 지원
    await initializeFirebase();
    await initializeFirebaseNotification();
    initializeFirebaseCrashlytics();
    await configureRevenueCatSDK();
  }

  static Future<void> initializeFirebase() async {
    FirebaseOptions currentPlatform = await initializeFirebaseOptions();
    await Firebase.initializeApp(
      name: BuildConfig.instance.getType() == BuildConfigType.dev
          ? "hairbe_dev"
          : BuildConfig.instance.getType() == BuildConfigType.prod
          ? "hairbe_prod"
          : "hairbe_qa",
      options: currentPlatform,
    );
  }

  static Future<FirebaseOptions> initializeFirebaseOptions() async {
    PackageInfo package = await PackageInfo.fromPlatform();
    const String name = "com.atowner.hairbe";
    return switch (package.packageName) {
      name => prod.DefaultFirebaseOptions.currentPlatform,
      "$name.dev" => dev.DefaultFirebaseOptions.currentPlatform,
      "$name.qa" => qa.DefaultFirebaseOptions.currentPlatform,
      _ => throw UnimplementedError(),
    };
  }

  static void initializeFirebaseCrashlytics(){
    if (BuildConfig.instance.getType() == BuildConfigType.prod) {
      // Pass all uncaught "fatal" errors from the framework to Crashlytics
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
  }

  static Future<void> initializeFirebaseNotification() async {
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    /// 런타임 시 FCM 자동 초기화 다시 사용 설정
    await messaging.setAutoInitEnabled(true);

    /// Android는 기본 설정이 foreground에서 푸시알림 수신 불가.
    /// 이를 FlutterLocalNotificationsPlugin으로 해결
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


      /// 안드로이드 버전이 13 이상일 경우 알림 허가를 받아야함.
      if (androidVersion >= 13) {
        await messaging.requestPermission(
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
      await messaging.requestPermission(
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
  }

  static Future<void> configureRevenueCatSDK() async {
    await Purchases.setLogLevel(LogLevel.debug);
    PurchasesConfiguration? configuration;

    if(Platform.isAndroid){
      configuration = PurchasesConfiguration(Env.rcAosKey);
    } else if(Platform.isIOS){
      configuration = PurchasesConfiguration(Env.rcIosKey);
    }

    if(configuration !=null){
      await Purchases.configure(configuration);
    }
  }

  static UpdateState checkUpdateState({
    required String minAppVersion,
    required String latestAppVersion,
    required String currentAppVersion,
  }) {
    final List<String> minParts = minAppVersion.split('.');
    final majorMin = int.parse(minParts[0]);
    final minorMin = int.parse(minParts[1]);
    final patchMin = int.parse(minParts[2]);

    final List<String> latestParts = latestAppVersion.split('.');
    final majorLatest = int.parse(latestParts[0]);
    final minorLatest = int.parse(latestParts[1]);
    final patchLatest = int.parse(latestParts[2]);

    final List<String> currentParts = currentAppVersion.split('.');
    final majorCur = int.parse(currentParts[0]);
    final minorCur = int.parse(currentParts[1].split('+')[0]);
    final patchCur = int.parse(currentParts[2].split('+')[1]);

    /// Force Update 알고리즘
    /// minAppVersion보다 낮으면 force update
    /// latestsAppVersion보다 낮으면 optional update
    if (majorMin > majorCur ||
        (majorMin >= majorCur && minorMin > minorCur) ||
        (majorMin >= majorCur && minorMin >= minorCur && patchMin > patchCur)) {
      /// Force Update
      return UpdateState.forceUpdate;
    } else if (majorLatest > majorCur ||
        (majorLatest >= majorCur && minorLatest > minorCur || (majorLatest >= majorCur && minorLatest >= minorCur && patchLatest > patchCur))) {
      /// Update
      return UpdateState.optionalUpdate;
    } else {
      return UpdateState.latestVersion;
    }
  }
}