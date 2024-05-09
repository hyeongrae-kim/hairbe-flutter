import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/user_state.dart';
import 'package:hairbe_front/common/repository/app_info_repository_impl.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/datasource/repository/payment_repository_impl.dart';
import 'package:hairbe_front/domain/model/user/user_payment_id_update_model.dart';
import 'package:hairbe_front/domain/repository/payment_repository.dart';
import 'package:hairbe_front/env/build_config.dart';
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
    final PaymentRepository paymentRepository = ref.read(paymentRepositoryProvider);

    // 로컬 저장소 내의 user 존재 확인
    final String? localUserUuid = userRepositoryImpl.getLocalUserUuid();
    final String? localUserToken = userRepositoryImpl.getLocalUserToken();
    final String? localUserPaymentId = userRepositoryImpl.getLocalUserPaymentId();
    if (localUserUuid == null || localUserToken == null) return UserState.init('init');

    // 리모트 저장소 user 정보 확인
    final bool existUser = await userRepositoryImpl.getUserExistence(localUserUuid);
    if (existUser == false) return UserState.init('init');
    final String? remoteUserToken = await FirebaseMessaging.instance.getToken();
    if (remoteUserToken == null) throw Exception("Fail to access FirebaseMessaging");

    // paymentId 값이 없을 경우 업데이트
    if(localUserPaymentId==null){
      String paymentId = await paymentRepository.getUserPaymentId();
      UserPaymentIdUpdateModel userPaymentIdUpdateModel = UserPaymentIdUpdateModel(paymentId: paymentId, username: localUserUuid);
      await userRepositoryImpl.updateUserPaymentId(userPaymentIdUpdateModel);
      await userRepositoryImpl.setLocalUserPaymentId(paymentId);
    }

    // token 값이 다를 경우 업데이트
    if (remoteUserToken != localUserToken) {
      UserFCMUpdateModel fcmUpdate = UserFCMUpdateModel(username: localUserToken, newToken: remoteUserToken, beforeToken: localUserToken);
      await userRepositoryImpl.updateUserFcmToken(fcmUpdate);
      await userRepositoryImpl.setLocalUserToken(remoteUserToken);
    }

    await paymentRepository.setUserName(localUserUuid);
    if (appInfoRepositoryImpl.deviceBuildType == BuildConfigType.prod) FirebaseAnalytics.instance.setUserId(id: localUserUuid);

    return UserState.exist(localUserUuid);
  }

  Future<UserState> registerNewUser({
    required bool privacyPolicyConsent,
    required bool advertisementConsent,
  }) async {
    final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);
    final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);
    final PaymentRepository paymentRepository = ref.read(paymentRepositoryProvider);

    final String? remoteUserToken = await FirebaseMessaging.instance.getToken();
    if (remoteUserToken == null) throw Exception("Fail to access FirebaseMessaging");
    final String deviceLnCode = appInfoRepositoryImpl.deviceLnCode;
    final String paymentId = await paymentRepository.getUserPaymentId();

    final UserCreateModel userCreateDataSend = UserCreateModel(
      deviceInfoRequest: DeviceInfoRequestModel(registrationToken: remoteUserToken),
      privacyPolicyAgreementRequest: PrivacyPolicyAgreementRequestModel(
        advertisementConsent: advertisementConsent,
        privacyPolicyConsent: privacyPolicyConsent,
      ),
      language: deviceLnCode.toUpperCase(),
      paymentId: paymentId,
    );

    final String userUuid = await userRepositoryImpl.getNewUserId(userCreateDataSend);
    await userRepositoryImpl.setLocalUserToken(remoteUserToken);
    await userRepositoryImpl.setLocalUserUuid(userUuid);
    await paymentRepository.setUserName(userUuid);
    ref.read(userInitProvider.notifier).update((state) => true);

    GACustomEvents.logFirstUser('InitUserOpen');
    return UserState.init(userUuid);
  }
}