import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:hairbe_front/env/build_config.dart';

class GACustomEvents {
  /// Define GA Events Name
  static const String initUserOpen = "InitUserOpen";
  static const String initUserEssentialCheck = "InitUserEssentialCheck";
  static const String initUserSelectCheck = "InitUserSelectCheck";
  static const String initUserEnterService = "InitUserEnterService";
  static const String userHistoryScreen = 'UserHistoryScreen';

  /// Define GA Custom Events
  static Future<void> logFirstUser(String eventName) async {
    if (BuildConfig.instance.getType() != BuildConfigType.dev || !kDebugMode) {
      await FirebaseAnalytics.instance.logEvent(
        name: eventName,
      );
    }
  }
  static Future<void> logButtonClick(String buttonName) async {
    if (BuildConfig.instance.getType() != BuildConfigType.dev || !kDebugMode) {
      await FirebaseAnalytics.instance.logEvent(
        name: buttonName,
      );
    }
  }
  static void logScreenView(String screenName) {
    if (BuildConfig.instance.getType() != BuildConfigType.dev || !kDebugMode) {
      FirebaseAnalytics.instance.logScreenView(screenName: screenName);
    }
  }
}

Future<void> gaEvent(String eventName, Map<String, dynamic>? eventParams) async {
  if (BuildConfig.instance.getType() == BuildConfigType.dev || !kDebugMode) {
    return;
  }
  await FirebaseAnalytics.instance.logEvent(
    name: eventName,
    parameters: eventParams,
  );
}

logScreenView(String screenName) {
  if (BuildConfig.instance.getType() == BuildConfigType.dev || kDebugMode) {
    return;
  }

  FirebaseAnalytics.instance.logScreenView(screenName: screenName);
}

Future<void> logButtonClick(String buttonName) async {
  if (BuildConfig.instance.getType() == BuildConfigType.dev || kDebugMode) {
    return;
  }

  await FirebaseAnalytics.instance.logEvent(
    name: buttonName,
  );
}
