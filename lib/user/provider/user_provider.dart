import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/user/model/user_create_model.dart';
import 'package:hairbe_front/user/model/user_fcm_update_model.dart';
import 'package:hairbe_front/user/repository/user_repository.dart';
import 'package:intl/intl.dart';

import '../../common/const/default_values.dart';

final userCreateParamsProvider = StateProvider<UserCreateModel>(
  (ref) => UserCreateModel(
    deviceInfoRequest: DeviceInfoRequestModel(registrationToken: ''),
    privacyPolicyAgreementRequest: PrivacyPolicyAgreementRequestModel(
      advertisementConsent: false,
      privacyPolicyConsent: false,
    ),
    language: KOREAN.toUpperCase(),
  ),
);

final userProvider = StateNotifierProvider((ref) {
  final repository = ref.watch(userRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);
  final userCreateParams = ref.watch(userCreateParamsProvider);
  final notifier = UserStateNotifier(
    storage: storage,
    repository: repository,
    userCreateData: userCreateParams,
  );

  return notifier;
});

class UserStateNotifier extends StateNotifier<ModelBase> {
  final FlutterSecureStorage storage;
  final UserRepository repository;
  final UserCreateModel userCreateData;

  UserStateNotifier({
    required this.storage,
    required this.repository,
    required this.userCreateData,
  }) : super(ModelLoading());

  checkUserState() async {
    final errorMsg = Intl.message('errorMsgLogin');
    String? name = await storage.read(key: USER_NAME_KEY);
    String? fcmToken = await storage.read(key: FCM_TOKEN_KEY);
    Model<bool> userExistResp;

    try {
      /// 캐싱 데이터 없으면 유저 초기 상태
      if (name == null || fcmToken == null) {
        logFirstUser('InitUserOpen');
        state = ModelError(message: INIT_USER_STATE);
        return;
      }

      /// 유저 존재 확인
      final resp = await repository.getUserExistence(name);
      if (resp.data == null || resp.success == false) {
        state = ModelError(message: errorMsg);
        return;
      }
      if (resp.data == false) {
        state = ModelError(message: INIT_USER_STATE);
        return;
      }

      userExistResp = resp;
    } catch (e) {
      state = ModelError(message: errorMsg);
      return;
    }

    try {
      /// FCM 토큰 검사.
      String? newToken = await FirebaseMessaging.instance.getToken();
      if (newToken == null) {
        state = ModelError(message: errorMsg);
        return;
      }

      // 토큰이 로컬에 저장된 값과 비교했을 때 유효하지 않으면 서버에 업데이트 후 로컬에 저장
      if (fcmToken != newToken) {
        UserFCMUpdateModel fcmUpdate = UserFCMUpdateModel(username: name, newToken: newToken, beforeToken: fcmToken);
        final successUpdate = await repository.updateUserFCMToken(userFCMUpdateModel: fcmUpdate);

        if (successUpdate.data == true) {
          await storage.write(key: FCM_TOKEN_KEY, value: newToken);
        } else {
          state = ModelError(message: INIT_USER_STATE);
          return;
        }
      }
    } catch (e) {
      state = ModelError(message: INIT_USER_STATE);
      return;
    }

    state = userExistResp;
    if(Env.instance.getType() == BuildType.prod){
      FirebaseAnalytics.instance.setUserId(id: name);
    }
    return;
  }

  /// 신규 유저시 Init Dialog에서 사용
  Future<void> getUserName() async {
    final errorMsg = Intl.message('errorMsgLogin');
    String? fcmToken = await FirebaseMessaging.instance.getToken();
    try {
      if (userCreateData.privacyPolicyAgreementRequest.privacyPolicyConsent == false) {
        return;
      }

      UserCreateModel userCreateDataSend = userCreateData.copyWith(
        deviceInfoRequest: DeviceInfoRequestModel(registrationToken: fcmToken ?? ''),
      );

      final resp = await repository.getNewUserId(userCreateDataSend);

      if (resp.data == null) {
        state = ModelError(message: errorMsg);
        return;
      }
      await storage.write(key: FCM_TOKEN_KEY, value: fcmToken);
      await storage.write(key: USER_NAME_KEY, value: resp.data);
      state = resp;
    } catch (e) {
      state = ModelError(message: errorMsg);
    }
  }
}
