import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/core/router/route_provider.dart';
import 'package:hairbe_front/presentation/editor/view/editor_payment_screen.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_screen.dart';

final outboundRouteProvider = Provider<OutboundRouteService>((ref) {
  final goRoute = ref.watch(routerProvider);
  return OutboundRouteService(
    FirebaseMessaging.instance,
    FlutterLocalNotificationsPlugin(),
    goRoute,
    ref,
  );
});

class OutboundRouteService {
  final FirebaseMessaging _firebaseMessagingInstance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  final GoRouter _goRoute;
  final Ref _ref;

  OutboundRouteService(
    this._firebaseMessagingInstance,
    this._flutterLocalNotificationsPlugin,
    this._goRoute,
    this._ref,
  );

  void initializeOutboundRoute() async {
    await _openFromTerminatedWithFcm();
    _openFromNotTerminatedWithFcm();
    _openFromAndroidForeground();
  }

  Future<void> _openFromTerminatedWithFcm() async {
    try {
      final RemoteMessage? message = await _firebaseMessagingInstance.getInitialMessage();

      if (message != null && message.data['type'] == 'editor') {
        String imageName = message.data['imgName'];
        await _ref.read(editorResultProvider.notifier).fetchDataWhenComplete(imageName);
        _goRoute.push(EditorResultScreen.routeName);
      }
    } catch(e){
      /// Todo: error logging
      return;
    }
  }

  void _openFromNotTerminatedWithFcm() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      await _onMessage(message.data);
    });
  }

  Future<void> _onMessage(Map<String, dynamic> data) async {
    try{
      String? type = data['type'];
      if (type != null && type == 'editor') {
        String? imageName = data['imgName'];
        if (imageName == null) return;

        final String currentRoutePath = _goRoute.routerDelegate.currentConfiguration.matches.last.matchedLocation;
        final String currentImageName = _ref.read(editorResultProvider).imageName;
        final bool hasResult = _ref.read(editorResultProvider).hasResult;

        if (currentRoutePath == EditorPaymentScreen.routeName) {
          return;
        } else if (currentRoutePath == EditorResultScreen.routeName) {
          if (currentImageName == imageName && hasResult) return;
          await _ref.read(editorResultProvider.notifier).fetchDataWhenComplete(imageName);
        } else {
          await _ref.read(editorResultProvider.notifier).fetchDataWhenComplete(imageName);
          _goRoute.push(EditorResultScreen.routeName);
        }
      }
    } catch(e){
      /// Todo: logging error
      return;
    }
  }

  Future<void> _openFromAndroidForeground() async {
    if (Platform.isIOS) return;
    await _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
        const AndroidNotificationChannel('high_importance_channel', 'high_importance_notification', importance: Importance.max));

    await _flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings("@mipmap/ic_launcher"),
      ),
      onDidReceiveNotificationResponse: (details) async {
        if(details.payload==null) return;
        Map<String, dynamic> data = jsonDecode(details.payload!);
        await _onMessage(data);
      },
    );
  }
}
