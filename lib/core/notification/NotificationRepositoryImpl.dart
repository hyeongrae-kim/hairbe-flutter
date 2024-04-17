import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationRepositoryProvider = Provider((ref) {
  final firebaseMessaging = FirebaseMessaging.instance;
  return NotificationRepositoryImpl._(firebaseMessaging);
});


class NotificationRepositoryImpl {
  FirebaseMessaging firebaseMessaging;

  NotificationRepositoryImpl._(this.firebaseMessaging);

  Stream<RemoteMessage> onMessageOpenedApp(){
    return FirebaseMessaging.onMessageOpenedApp;
  }
}