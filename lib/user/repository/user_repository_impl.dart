import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/domain/model/user/user_payment_id_update_model.dart';
import 'package:hairbe_front/user/datasource/user_local_data_source.dart';
import 'package:hairbe_front/user/model/user_create_model.dart';
import 'package:hairbe_front/user/model/user_fcm_update_model.dart';

import '../datasource/user_remote_data_source.dart';

final userRepositoryImplProvider = Provider((ref) {
  UserLocalDataSource userLocalDataSource = ref.watch(userLocalDataSourceProvider);
  UserRemoteDataSource userRemoteDataSource = ref.watch(userRemoteDataSourceProvider);
  return UserRepositoryImpl._(userLocalDataSource, userRemoteDataSource);
});

class UserRepositoryImpl {
  final UserLocalDataSource userLocalDataSource;
  final UserRemoteDataSource userRemoteDataSource;

  UserRepositoryImpl._(
    this.userLocalDataSource,
    this.userRemoteDataSource,
  );

  /// from local db
  String? getLocalUserUuid() => userLocalDataSource.getUserId();

  String? getLocalUserToken() => userLocalDataSource.getUserToken();

  String? getLocalUserPaymentId() => userLocalDataSource.getUserPaymentId();

  Future<void> setLocalUserToken(String token) async => await userLocalDataSource.setUserToken(token);

  Future<void> setLocalUserUuid(String uuid) async => await userLocalDataSource.setUserUuid(uuid);

  Future<void> setLocalUserPaymentId(String paymentId) async => await userLocalDataSource.setUserPaymentId(paymentId);

  Future<int> getUserOsVersion() async => await userLocalDataSource.getUserOsVersion();

  /// from remote db
  Future<bool> getUserExistence(String uuid) async {
    final resp = await userRemoteDataSource.getUserExistence(uuid);
    if (resp.data == null || !resp.success) throw Exception("Fail to get User Exist Info");
    return resp.data!;
  }

  Future<String> getNewUserId(UserCreateModel userCreateModel) async {
    final resp = await userRemoteDataSource.getNewUserId(userCreateModel);
    if (resp.data == null || !resp.success) throw Exception("Fail to get Create New User");
    return resp.data!;
  }

  Future<bool> updateUserFcmToken(UserFCMUpdateModel userFCMUpdateModel) async {
    final resp = await userRemoteDataSource.updateUserFCMToken(userFCMUpdateModel: userFCMUpdateModel);
    if (resp.data == null || resp.data == false || !resp.success) throw Exception("Fail to update User FCM Token");
    return resp.data!;
  }

  Future<bool> updateUserPaymentId(UserPaymentIdUpdateModel userPaymentIdUpdateModel) async {
    final resp = await userRemoteDataSource.updatePaymentId(userPaymentIdUpdateModel: userPaymentIdUpdateModel);
    if (resp.data == null || resp.data == false || !resp.success) throw Exception("Fail to update User FCM Token");
    return resp.data!;
  }
}
