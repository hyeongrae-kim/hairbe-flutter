import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationProvider = Provider<NotificationService>((ref) {
  return NotificationService._(
    FirebaseMessaging.instance,
    FlutterLocalNotificationsPlugin(),
  );
});

class NotificationService {
  final FirebaseMessaging _firebaseMessagingInstance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  NotificationService._(this._firebaseMessagingInstance, this._flutterLocalNotificationsPlugin);

  void initialize() {
    _subscribeForegroundMessage();
  }

  void _subscribeForegroundMessage() {
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
  }

  // void _subscribeBackgroundMessage() {
  //   FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);
  // }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    String? title = message.notification?.title;
    String? body = message.notification?.body;

    if (title != null && body != null && Platform.isAndroid) {
      const details = NotificationDetails(android: AndroidNotificationDetails('high_importance_channel', 'high_importance_notification'));
      await _flutterLocalNotificationsPlugin.show(0, title, body, details);
    }
  }

// @pragma('vm:entry-point') // prevent delete when tree shaking
// Future<void> _onBackgroundMessage(RemoteMessage message) async {}
}
