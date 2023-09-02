import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/user/model/user_create_model.dart';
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
      // storage.delete(key: 'name');
      String? name = await storage.read(key: "name");

      if (name == null) {
        logFirstUser('InitUserOpen');
        state = ModelError(message: 'First Login');
        return;
      }

      final resp = await repository.getUserExistence(name);

      if (resp.data == null) {
        state = ModelError(message: 'Login Error');
        return;
      } else if (!resp.data!) {
        state = ModelError(message: 'First Login');
        return;
      }
      name = await storage.read(key: "name");

      /// GA set user
      if(Env.instance.getType() == BuildType.prod){
        FirebaseAnalytics.instance.setUserId(id: name!);
      }

      state = resp;
    } catch (e) {
      state = ModelError(message: 'Login Error');
    }
  }

  getUserName() async {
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
      await storage.write(key: "name", value: resp.data);
      state = resp;
    } catch (e) {
      state = ModelError(message: 'Login Error');
    }
  }
}
