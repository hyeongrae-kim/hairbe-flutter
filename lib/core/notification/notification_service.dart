import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/core/router/route_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_screen.dart';
import 'package:hairbe_front/presentation/editor/editor_state_provider.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';

final notificationProvider = Provider<NotificationService>((ref) {
  final goRouter = ref.watch(routerProvider);
  final userRepositoryImpl = ref.watch(userRepositoryImplProvider);
  return NotificationService._(
    FirebaseMessaging.instance,
    FlutterLocalNotificationsPlugin(),
    userRepositoryImpl,
    goRouter,
    ref,
  );
});

class NotificationService {
  final FirebaseMessaging _firebaseMessagingInstance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  final UserRepositoryImpl _userRepositoryImpl;
  final GoRouter _goRouter;
  final Ref _ref;

  NotificationService._(this._firebaseMessagingInstance, this._flutterLocalNotificationsPlugin, this._userRepositoryImpl, this._goRouter, this._ref);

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
    final String? title = message.notification?.title;
    final String? body = message.notification?.body;
    final String? messageImageName = message.data['imgName'];

    final currentRoutePath = _goRouter.routerDelegate.currentConfiguration.matches.last.matchedLocation;
    final currentImageName = _ref.read(editorResultProvider).imageName;

    if(currentRoutePath==EditorResultScreen.routeName && currentImageName==messageImageName){
      await _ref.read(editorResultProvider.notifier).fetchDataWhenComplete(messageImageName!);
    }
    if (title != null && body != null && Platform.isAndroid) {
      const details = NotificationDetails(android: AndroidNotificationDetails('high_importance_channel', 'high_importance_notification'));
      await _flutterLocalNotificationsPlugin.show(0, title, body, details);
    }
  }

  // Future<void> getNotificationPermission() async {
  //   if(Platform.isAndroid){
  //     int version = await _userRepositoryImpl.getUserOsVersion();
  //     if(version<13) return;
  //   }
  //   final resp = await _firebaseMessagingInstance.requestPermission(
  //     alert: true,
  //     announcement: false,
  //     badge: false,
  //     carPlay: false,
  //     criticalAlert: false,
  //     provisional: false,
  //     sound: true,
  //   );
  //   if(Platform.isIOS){
  //     await _firebaseMessagingInstance.setForegroundNotificationPresentationOptions(
  //       alert: true,
  //       badge: false,
  //       sound: true,
  //     );
  //   }
  // }

// @pragma('vm:entry-point') // prevent delete when tree shaking
// Future<void> _onBackgroundMessage(RemoteMessage message) async {}
}
