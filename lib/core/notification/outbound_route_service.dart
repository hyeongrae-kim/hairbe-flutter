import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/router/route_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';
import 'package:hairbe_front/haireditor/view/editor_result_screen.dart';

final outboundRouteProvider = Provider<OutboundRouteService>((ref) {
  final goRoute = ref.watch(routerProvider);
  final hairEditorRepository = ref.watch(hairEditorRepositoryImplProvider);
  return OutboundRouteService(
    FirebaseMessaging.instance,
    FlutterLocalNotificationsPlugin(),
    goRoute,
    ref,
    hairEditorRepository,
  );
});

class OutboundRouteService {
  final FirebaseMessaging _firebaseMessagingInstance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  final GoRouter _goRoute;
  final Ref _ref;
  final HairEditorRepositoryImpl _hairEditorRepositoryImpl;

  OutboundRouteService(
    this._firebaseMessagingInstance,
    this._flutterLocalNotificationsPlugin,
    this._goRoute,
    this._ref,
    this._hairEditorRepositoryImpl,
  );

  void initializeOutboundRoute() async {
    await _openFromTerminatedWithFcm();
    _openFromNotTerminatedWithFcm();
    _openFromAndroidForeground();
  }

  Future<void> _openFromTerminatedWithFcm() async {
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      String? type = initialMessage.data['type'];
      if (type == 'editor') {
        bool? updated = _hairEditorRepositoryImpl.getEditorImageUpdate();
        String? imgName = _hairEditorRepositoryImpl.getEditorImageName();
        String? imgUrl = initialMessage.data['img_url'];
        if (imgName == null || imgUrl == null || updated==null) return;
        if (updated == false) {
          try{
            Uint8List rawData = await _hairEditorRepositoryImpl.downloadImageFromServer(imgUrl);
            bool saveImg = await _hairEditorRepositoryImpl.saveWatermarkImgToResultDir(rawData);
            if(saveImg){
              await _ref.read(hairEditorRepositoryImplProvider).setEditorImageUpdate(true);
              _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
              _goRoute.push(EditorResultScreen.routeName);
            } else{
              _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.error);
              _goRoute.push(EditorResultScreen.routeName);
            }
          } catch(e){
            _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.error);
            _goRoute.push(EditorResultScreen.routeName);
          }
        } else if(updated==true){
          _goRoute.push(EditorResultScreen.routeName);
        }
      } else if (type == 'update_editor') {
        bool? updated = _hairEditorRepositoryImpl.getEditorImageUpdate();
        String? imgName = _hairEditorRepositoryImpl.getEditorImageName();
        String? messageImgName = initialMessage.data['imgName'];

        if (imgName == null || messageImgName == null || updated==null) return;
        if (updated == false) {
          try{
            String imgUrl = await _hairEditorRepositoryImpl.getResultImgUrlFromServer(messageImgName, 'WOMAN');
            Uint8List rawData = await _hairEditorRepositoryImpl.downloadImageFromServer(imgUrl);
            bool saveImg = await _hairEditorRepositoryImpl.saveWatermarkImgToResultDir(rawData);
            if(saveImg){
              await _ref.read(hairEditorRepositoryImplProvider).setEditorImageUpdate(true);
              _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
              _goRoute.push(EditorResultScreen.routeName);
            } else{
              _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.error);
              _goRoute.push(EditorResultScreen.routeName);
            }
          } catch(e){
            _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.error);
            _goRoute.push(EditorResultScreen.routeName);
          }
        } else {
          _goRoute.push(EditorResultScreen.routeName);
        }
      }
    }
  }

  void _openFromNotTerminatedWithFcm() {
    FirebaseMessaging.onMessageOpenedApp.listen(_openAppFromNotificationWhenNotTerm);
  }

  Future<void> _onAndroidMessage(Map<String, dynamic> data) async {
    String? type = data['type'];
    final String currentRoutePath = _goRoute.routerDelegate.currentConfiguration.matches.last.matchedLocation;
    bool? updated = _hairEditorRepositoryImpl.getEditorImageUpdate();
    String? imgName = _hairEditorRepositoryImpl.getEditorImageName();
    if (type == 'editor') {
      String? imgUrl = data['img_url'];
      if (imgName == null || updated == null || imgUrl == null || !imgUrl.contains(imgName)) return;
    } else if (data['type'] == 'update_editor') {
      String? messageImgName = data['imgName'];
      if (imgName == null || updated == null || messageImgName == null || messageImgName!=imgName) return;
    }
    if (updated==true) {
      if (currentRoutePath != EditorResultScreen.routeName) {
        _goRoute.push(EditorResultScreen.routeName);
      }
    }
    // android 는 background, terminate 상태에서는 fcm 관리. _onAndroidMessage는 foreground만 해당
    // } else {
    //   await _ref.read(hairEditorProvider.notifier).checkEditorState();
    //   if(_ref.read(hairEditorStateProvider) == HairEditorState.complete && currentRoutePath != EditorResultScreen.routeName){
    //     _goRoute.push(EditorResultScreen.routeName);
    //   }
    // }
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
        if (details.payload == null) return;
        Map<String, dynamic> data = jsonDecode(details.payload!);
        await _onAndroidMessage(data);
      },
    );
  }

  void _openAppFromNotificationWhenNotTerm(RemoteMessage message) async {
    String? type = message.data['type'];
    final String currentRoutePath = _goRoute.routerDelegate.currentConfiguration.matches.last.matchedLocation;
    bool? updated = _hairEditorRepositoryImpl.getEditorImageUpdate();
    String? imgName = _hairEditorRepositoryImpl.getEditorImageName();
    if (type == 'editor') {
      String? imgUrl = message.data['img_url'];
      if (imgName == null || updated == null || imgUrl == null) return;
    } else if (message.data['type'] == 'update_editor') {
      String? messageImgName = message.data['imgName'];
      if (imgName == null || updated == null || messageImgName == null) return;
    }
    if (updated==true) {
      if (currentRoutePath != EditorResultScreen.routeName) {
        _goRoute.push(EditorResultScreen.routeName);
      }
    } else {
      await _ref.read(hairEditorProvider.notifier).checkEditorState();
      if(_ref.read(hairEditorStateProvider) == HairEditorState.complete && currentRoutePath != EditorResultScreen.routeName){
        _goRoute.push(EditorResultScreen.routeName);
      }
    }
  }
}
