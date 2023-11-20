import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:hairbe_front/env/Env.dart';

Future<void> gaEvent(String eventName, Map<String, dynamic>? eventParams) async {
  if (Env.instance.getType() == BuildType.dev || kDebugMode) {
    return;
  }
  await FirebaseAnalytics.instance.logEvent(
    name: eventName,
    parameters: eventParams,
  );
}

logScreenView(String screenName) {
  if (Env.instance.getType() == BuildType.dev || kDebugMode) {
    return;
  }

  FirebaseAnalytics.instance.logScreenView(screenName: screenName);
}

Future<void> logButtonClick(String buttonName) async {
  if (Env.instance.getType() == BuildType.dev || kDebugMode) {
    return;
  }

  await FirebaseAnalytics.instance.logEvent(
    name: buttonName,
  );
}

Future<void> logFirstUser(String eventName) async {
  if (Env.instance.getType() == BuildType.dev || kDebugMode) {
    return;
  }

  await FirebaseAnalytics.instance.logEvent(
    name: eventName,
  );
}
