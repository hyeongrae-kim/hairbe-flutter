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

final userCreateParamsProvider = StateProvider<UserCreateModel>(
  (ref) => UserCreateModel(
    deviceInfoRequest: DeviceInfoRequestModel(registrationToken: ''),
    privacyPolicyAgreementRequest: PrivacyPolicyAgreementRequestModel(
      advertisementConsent: false,
      privacyPolicyConsent: false,
    ),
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
  }) : super(ModelLoading()) {
    checkUserState();
  }

  checkUserState() async {
    try {
      String? name = await storage.read(key: "name");

      if (name == null) {
        logFirstUser('InitUserOpen');
        state = ModelError(message: 'First Login');
        return;
      }

      final resp = await repository.getUserExistence(name);

      if (resp.data == null || resp.success==false) {
        state = ModelError(message: 'Login Error');
        return;
      }
      if (resp.data ==false) {
        state = ModelError(message: 'First Login');
        return;
      }

      /// FCM 토큰 검사.
      String? beforeToken = await storage.read(key: 'fcmToken');
      String? newToken = await FirebaseMessaging.instance.getToken();
      if(newToken==null){
        state = ModelError(message: 'FCM 토큰값에 에러가 발생하였습니다.');
        return;
      }

      // 토큰이 로컬에 저장된 값과 비교했을 때 유효하지 않으면 서버에 업데이트 후 로컬에 저장
      if(beforeToken==null || beforeToken!=newToken){
        UserFCMUpdateModel fcmUpdate = UserFCMUpdateModel(username: name, newToken: newToken, beforeToken: beforeToken ?? "");
        final successUpdate = await repository.updateUserFCMToken(userFCMUpdateModel: fcmUpdate);


        if(successUpdate.success==false || successUpdate.data==null || successUpdate.data==false){
          state = ModelError(message: 'FCM 토큰 업데이트 과정에서\n 에러가 발생하였습니다.');
          return;
        } else {
          await storage.write(key: 'fcmToken', value: newToken);
        }
      }

      /// GA set user
      if(Env.instance.getType() == BuildType.prod){
        FirebaseAnalytics.instance.setUserId(id: name);
      }

      state = resp;
    } catch (e) {
      state = ModelError(message: 'Login Error');
    }
  }

  /// 신규 유저시 Init Dialog에서 사용
  Future<void> getUserName() async {
    String? fcmToken = await FirebaseMessaging.instance.getToken();
    try {
      if (userCreateData.privacyPolicyAgreementRequest.privacyPolicyConsent ==
          false) {
        return;
      }

      UserCreateModel userCreateDataSend = userCreateData.copyWith(
        deviceInfoRequest:
            DeviceInfoRequestModel(registrationToken: fcmToken ?? ''),
      );

      final resp = await repository.getNewUserId(userCreateDataSend);

      if (resp.data == null) {
        state = ModelError(message: 'Login Error');
        return;
      }
      await storage.write(key: 'fcmToken', value: fcmToken);
      await storage.write(key: "name", value: resp.data);
      state = resp;
    } catch (e) {
      state = ModelError(message: 'Login Error');
    }
  }
}
