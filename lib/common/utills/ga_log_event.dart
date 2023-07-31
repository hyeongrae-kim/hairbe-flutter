import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:hairbe_front/env/Env.dart';

Future<void> gaEvent(
    String eventName, Map<String, dynamic>? eventParams) async {
  if (Env.instance == BuildType.dev) {
    return;
  }
  await FirebaseAnalytics.instance.logEvent(
    name: eventName,
    parameters: eventParams,
  );
}

logScreenView(String screenName) {
  if (Env.instance == BuildType.dev) {
    return;
  }
  FirebaseAnalytics.instance.logScreenView(screenName: screenName);
}

Future<void> logButtonClick(String buttonName) async {
  if (Env.instance == BuildType.dev) {
    return;
  }

  await FirebaseAnalytics.instance.logEvent(
    name: 'button_click',
    parameters: {
      'button_name': buttonName,
    },
  );
}

Future<void> logFirstUser(String eventName) async {
  if (Env.instance == BuildType.dev) {
    return;
  }

  await FirebaseAnalytics.instance.logEvent(
    name: 'init_user_log',
    parameters: {
      'event_name': eventName,
    },
  );
}
