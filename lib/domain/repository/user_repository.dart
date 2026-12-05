import 'package:hairbe_front/domain/model/user/user_create_model.dart';
import 'package:hairbe_front/domain/model/user/user_fcm_update_model.dart';
import 'package:hairbe_front/domain/model/user/user_payment_id_update_model.dart';

abstract interface class UserRepository {
  /// from local db
  String? getLocalUserUuid();

  String? getLocalUserToken();

  String? getLocalUserPaymentId();

  Future<void> setLocalUserToken(String token);

  Future<void> setLocalUserUuid(String uuid);

  Future<void> setLocalUserPaymentId(String paymentId);

  Future<int> getUserOsVersion();

  /// from remote db
  Future<bool> getUserExistence(String uuid);

  Future<String> getNewUserId(UserCreateModel userCreateModel);

  Future<bool> updateUserFcmToken(UserFCMUpdateModel userFCMUpdateModel);

  Future<bool> updateUserPaymentId(UserPaymentIdUpdateModel userPaymentIdUpdateModel);
}
