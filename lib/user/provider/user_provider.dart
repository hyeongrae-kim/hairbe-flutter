import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/user_state.dart';
import 'package:hairbe_front/common/repository/app_info_repository_impl.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/user/model/user_create_model.dart';
import 'package:hairbe_front/user/model/user_fcm_update_model.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';


final userInitProvider = StateProvider<bool>((ref) => false);

final userNotifierProvider = AsyncNotifierProvider<UserNotifier, UserState>(UserNotifier.new);

class UserNotifier extends AsyncNotifier<UserState> {
  @override
  FutureOr<UserState> build() async {
    return await checkUserState();
  }

  Future<UserState> checkUserState() async {
    final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);
    final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);

    // 로컬 저장소 내의 user 존재 확인
    final String? localUserUuid = await userRepositoryImpl.getLocalUserUuid();
    final String? localUserToken = await userRepositoryImpl.getLocalUserToken();
    if (localUserUuid == null || localUserToken == null) return UserState.init('init');

    // 리모트 저장소 user 정보 확인
    final bool existUser = await userRepositoryImpl.getUserExistence(localUserUuid);
    if (existUser == false) return UserState.init('init');
    final String? remoteUserToken = await FirebaseMessaging.instance.getToken();
    if (remoteUserToken == null) throw Exception("Fail to access FirebaseMessaging");

    // token 값이 다를 경우 업데이트
    if (remoteUserToken != localUserToken) {
      UserFCMUpdateModel fcmUpdate = UserFCMUpdateModel(username: localUserToken, newToken: remoteUserToken, beforeToken: localUserToken);
      await userRepositoryImpl.updateUserFcmToken(fcmUpdate);
      await userRepositoryImpl.setLocalUserToken(remoteUserToken);
    }

    if (appInfoRepositoryImpl.deviceBuildType == BuildType.prod) FirebaseAnalytics.instance.setUserId(id: localUserUuid);

    return UserState.exist(localUserUuid);
  }

  Future<UserState> registerNewUser({
    required bool privacyPolicyConsent,
    required bool advertisementConsent,
  }) async {
    final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);
    final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);

    final String? remoteUserToken = await FirebaseMessaging.instance.getToken();
    if (remoteUserToken == null) throw Exception("Fail to access FirebaseMessaging");
    final String deviceLnCode = appInfoRepositoryImpl.deviceLnCode;

    final UserCreateModel userCreateDataSend = UserCreateModel(
      deviceInfoRequest: DeviceInfoRequestModel(registrationToken: remoteUserToken),
      privacyPolicyAgreementRequest: PrivacyPolicyAgreementRequestModel(
        advertisementConsent: advertisementConsent,
        privacyPolicyConsent: privacyPolicyConsent,
      ),
      language: deviceLnCode.toUpperCase(),
    );

    final String userUuid = await userRepositoryImpl.getNewUserId(userCreateDataSend);
    await userRepositoryImpl.setLocalUserToken(remoteUserToken);
    await userRepositoryImpl.setLocalUserUuid(userUuid);
    ref.read(userInitProvider.notifier).update((state) => true);

    GACustomEvents.logFirstUser('InitUserOpen');
    return UserState.init(userUuid);
  }
}