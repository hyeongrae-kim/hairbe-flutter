import 'package:hairbe_front/datasource/datasource/user_local_datasource.dart';
import 'package:hairbe_front/datasource/datasource/user_remote_datasource.dart';
import 'package:hairbe_front/domain/model/user/user_create_model.dart';
import 'package:hairbe_front/domain/model/user/user_fcm_update_model.dart';
import 'package:hairbe_front/domain/model/user/user_payment_id_update_model.dart';
import 'package:hairbe_front/domain/repository/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource _userLocalDataSource;
  final UserRemoteDataSource _userRemoteDataSource;

  UserRepositoryImpl(this._userLocalDataSource, this._userRemoteDataSource);

  /// from local db
  @override
  String? getLocalUserUuid() => _userLocalDataSource.getUserId();

  @override
  String? getLocalUserToken() => _userLocalDataSource.getUserToken();

  @override
  String? getLocalUserPaymentId() => _userLocalDataSource.getUserPaymentId();

  @override
  Future<void> setLocalUserToken(String token) async => await _userLocalDataSource.setUserToken(token);

  @override
  Future<void> setLocalUserUuid(String uuid) async => await _userLocalDataSource.setUserUuid(uuid);

  @override
  Future<void> setLocalUserPaymentId(String paymentId) async => await _userLocalDataSource.setUserPaymentId(paymentId);

  @override
  Future<int> getUserOsVersion() async => await _userLocalDataSource.getUserOsVersion();

  /// from remote db
  @override
  Future<bool> getUserExistence(String uuid) async {
    final resp = await _userRemoteDataSource.getUserExistence(uuid);
    if (resp.data == null || !resp.success) throw Exception("Fail to get User Exist Info");
    return resp.data!;
  }

  @override
  Future<String> getNewUserId(UserCreateModel userCreateModel) async {
    final resp = await _userRemoteDataSource.getNewUserId(userCreateModel);
    if (resp.data == null || !resp.success) throw Exception("Fail to get Create New User");
    return resp.data!;
  }

  @override
  Future<bool> updateUserFcmToken(UserFCMUpdateModel userFCMUpdateModel) async {
    final resp = await _userRemoteDataSource.updateUserFCMToken(userFCMUpdateModel: userFCMUpdateModel);
    if (resp.data == null || resp.data == false || !resp.success) throw Exception("Fail to update User FCM Token");
    return resp.data!;
  }

  @override
  Future<bool> updateUserPaymentId(UserPaymentIdUpdateModel userPaymentIdUpdateModel) async {
    final resp = await _userRemoteDataSource.updatePaymentId(userPaymentIdUpdateModel: userPaymentIdUpdateModel);
    if (resp.data == null || resp.data == false || !resp.success) throw Exception("Fail to update User FCM Token");
    return resp.data!;
  }
}
