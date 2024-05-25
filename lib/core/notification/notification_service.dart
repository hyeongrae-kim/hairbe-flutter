import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/router/route_provider.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_bald_state_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_process_text_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final notificationProvider = Provider<NotificationService>((ref) {
  final goRouter = ref.watch(routerProvider);
  final userRepositoryImpl = ref.watch(userRepositoryImplProvider);
  final hairEditorRepositoryImpl = ref.watch(hairEditorRepositoryImplProvider);
  return NotificationService._(
    FirebaseMessaging.instance,
    FlutterLocalNotificationsPlugin(),
    userRepositoryImpl,
    hairEditorRepositoryImpl,
    goRouter,
    ref,
  );
});

class NotificationService {
  final FirebaseMessaging _firebaseMessagingInstance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  final UserRepositoryImpl _userRepositoryImpl;
  final HairEditorRepositoryImpl _hairEditorRepositoryImpl;
  final GoRouter _goRouter;
  final Ref _ref;

  NotificationService._(
    this._firebaseMessagingInstance,
    this._flutterLocalNotificationsPlugin,
    this._userRepositoryImpl,
    this._hairEditorRepositoryImpl,
    this._goRouter,
    this._ref,
  );

  void initialize() {
    _subscribeForegroundMessage();
    // _subscribeBackgroundMessage();
  }

  void _subscribeForegroundMessage() {
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
  }

  // void _subscribeBackgroundMessage() {
  //   FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);
  // }
  //
  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final SharedPreferences pref = _ref.read(sharedPreferencesProvider).requireValue;
    final data = message.data;
    String? type = data['type'];
    String? title = message.notification?.title;
    String? body = message.notification?.body;
    if (type == 'editor') {
      String? key = data['key'];
      if (key == 'Bald_msg') {
        // (구) 대머리 요청
        String baldState = _ref.read(hairEditorBaldStateProvider);
        if (baldState == BALD_STATE_INIT) {
          return;
        }
        final Directory dir = _ref.read(tempDirProvider).requireValue;
        String? imgUrl = data['img_url'];
        String dirPath = '${dir.path}/EditorBaldImages';
        String imgPath = '$dirPath/baldImage.png';
        if (imgUrl == null) {
          // 서버 전송 에러
          _ref.read(hairEditorBaldStateProvider.notifier).update((state) => BALD_STATE_ERROR);
          _ref.read(hairEditorBaldRankProvider.notifier).update((state) => null);
          return;
        } else if (imgUrl == '') {
          // 얼굴 인식 에러
          _ref.read(hairEditorBaldStateProvider.notifier).update((state) => BALD_STATE_ERROR_FACE_RECOG);
          _ref.read(hairEditorBaldRankProvider.notifier).update((state) => null);
          return;
        }
        bool saveImg = await downloadAndSaveImg(imgUrl: imgUrl, dirPath: dirPath, imgPath: imgPath, isResult: false);

        _ref.read(hairEditorBaldRankProvider.notifier).update((state) => null);
        if (saveImg) {
          _ref.read(hairEditorBaldStateProvider.notifier).update((state) => imgPath);
          _ref.read(hairEditorBaldViewProvider.notifier).update((state) => true);
        } else {
          // 이미지 저장 에러
          _ref.read(hairEditorBaldStateProvider.notifier).update((state) => BALD_STATE_ERROR);
          return;
        }
      } else {
        // (구) 남자헤어, 앞머리 요청
        if (title != null && body != null) {
          // 푸시알림
          if (Platform.isAndroid && message.notification != null) {
            const details = NotificationDetails(android: AndroidNotificationDetails('high_importance_channel', 'high_importance_notification'));
            await _flutterLocalNotificationsPlugin.show(0, title, body, details, payload: jsonEncode(message.data));
          }
          return;
        } else {
          // 데이터
          _ref.read(imageProcessTextProvider.notifier).update((state) => IMAGE_PROCESS_SECOND_TEXT);
          String? imgUrl = data['img_url'];
          String? prefImageName = _ref.read(hairEditorRepositoryImplProvider).getEditorImageName();
          if (imgUrl == null || prefImageName == null) {
            handleEditorError();
            return;
          } else if(!imgUrl.contains(prefImageName)){
            return;
          }
          Uint8List rawData = await _hairEditorRepositoryImpl.downloadImageFromServer(imgUrl);
          bool saveImg = await _hairEditorRepositoryImpl.saveWatermarkImgToResultDir(rawData);
          if (saveImg) {
            pref.setBool(EDITOR_UPDATE_KEY, true);
            _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
          } else {
            handleEditorError();
          }
        }
      }
    } else if (type == "update_editor") {
      try {
        final String? title = message.notification?.title;
        final String? body = message.notification?.body;
        final String? messageImageName = message.data['imgName'];
        final String? status = message.data['status'];

        if (status == "Error" || messageImageName == null) {
          handleEditorError();
          return;
        }
        if (title != null && body != null) {
          // 푸시알림
          if (Platform.isAndroid && message.notification != null) {
            const details = NotificationDetails(android: AndroidNotificationDetails('high_importance_channel', 'high_importance_notification'));
            await _flutterLocalNotificationsPlugin.show(0, title, body, details, payload: jsonEncode(message.data));
          }
          return;
        } else {
          String? prefImageName = _ref.read(hairEditorRepositoryImplProvider).getEditorImageName();
          if (prefImageName != messageImageName) return;
          _ref.read(imageProcessTextProvider.notifier).update((state) => IMAGE_PROCESS_SECOND_TEXT);
          String imgUrl = await _hairEditorRepositoryImpl.getResultImgUrlFromServer(messageImageName, 'WOMAN');
          Uint8List rawData = await _hairEditorRepositoryImpl.downloadImageFromServer(imgUrl);
          bool saveImg = await _hairEditorRepositoryImpl.saveWatermarkImgToResultDir(rawData);
          if (saveImg) {
            pref.setBool(EDITOR_UPDATE_KEY, true);
            _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
          } else {
            handleEditorError();
            return;
          }
        }
      } catch (e) {
        handleEditorError();
        return;
      }
    }
  }

  @pragma('vm:entry-point') // prevent delete when tree shaking
  Future<void> onBackgroundMessage(RemoteMessage message) async {
    final data = message.data;
    final SharedPreferences pref = _ref.read(sharedPreferencesProvider).requireValue;
    await pref.reload();

    String? type = data['type'];
    String? key = data['key'];
    String? title = message.notification?.title;
    if (type == 'editor') {
      if (key == 'Bald_msg') return;
      if (title != null) return;
      String? imgUrl = data['img_url'];
      String? prefImageName = _ref.read(hairEditorRepositoryImplProvider).getEditorImageName();

      if (imgUrl == null || prefImageName == null) {
        await handleEditorError();
        return;
      } else if(!imgUrl.contains(prefImageName)){
        return;
      }

      Uint8List rawData = await _hairEditorRepositoryImpl.downloadImageFromServer(imgUrl);
      bool saveImg = await _hairEditorRepositoryImpl.saveWatermarkImgToResultDir(rawData);

      if (saveImg) {
        await pref.setBool(EDITOR_UPDATE_KEY, true);
        _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
      } else {
        await handleEditorError();
      }
    } else if (type == 'update_editor') {
      try {
        final String? title = message.notification?.title;
        if (title != null) return;
        final String? messageImageName = message.data['imgName'];
        final String? status = message.data['status'];
        if (status == "Error" || messageImageName == null) {
          handleEditorError();
          return;
        }
        String? prefImageName = _ref.read(hairEditorRepositoryImplProvider).getEditorImageName();
        if (prefImageName != messageImageName) return;

        String imgUrl = await _hairEditorRepositoryImpl.getResultImgUrlFromServer(messageImageName, 'WOMAN');
        Uint8List rawData = await _hairEditorRepositoryImpl.downloadImageFromServer(imgUrl);
        bool saveImg = await _hairEditorRepositoryImpl.saveWatermarkImgToResultDir(rawData);
        if (saveImg) {
          pref.setBool('image_updated', true);
          _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
        } else {
          handleEditorError();
          return;
        }
      } catch (e) {
        handleEditorError();
        return;
      }
    }
  }

  Future<void> handleEditorError() async {
    _ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.error);
    await _hairEditorRepositoryImpl.removeEditorImageLocalValues();
  }
}
