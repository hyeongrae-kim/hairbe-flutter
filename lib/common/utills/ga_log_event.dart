import 'package:firebase_analytics/firebase_analytics.dart';

Future<void> gaEvent(String eventName, Map<String, dynamic>? eventParams) async {
  await FirebaseAnalytics.instance.logEvent(
    name: eventName,
    parameters: eventParams,
  );
}

logScreenView(String screenName){
  FirebaseAnalytics.instance.logScreenView(screenName: screenName);
}