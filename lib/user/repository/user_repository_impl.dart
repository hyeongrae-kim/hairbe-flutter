import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  Future<String?> getLocalUserUuid() async => await userLocalDataSource.getUserId();
  Future<String?> getLocalUserToken() async => await userLocalDataSource.getUserToken();

  Future<void> setLocalUserToken(String token) async {
    final bool resp = await userLocalDataSource.setUserToken(token);
    if(!resp) throw Exception("Fail to set user token to local db");
    return;
  }

  Future<void> setLocalUserUuid(String uuid) async {
    final bool resp = await userLocalDataSource.setUserUuid(uuid);
    if(!resp) throw Exception("Fail to set user uuid to local db");
    return;
  }

  /// from remote db
  Future<bool> getUserExistence(String uuid) async {
    final resp = await userRemoteDataSource.getUserExistence(uuid);
    if(resp.data==null || !resp.success) throw Exception("Fail to get User Exist Info");
    return resp.data!;
  }

  Future<String> getNewUserId(UserCreateModel userCreateModel) async {
    final resp = await userRemoteDataSource.getNewUserId(userCreateModel);
    if(resp.data==null || !resp.success) throw Exception("Fail to get Create New User");
    return resp.data!;
  }

  Future<bool> updateUserFcmToken(UserFCMUpdateModel userFCMUpdateModel) async {
    final resp = await userRemoteDataSource.updateUserFCMToken(userFCMUpdateModel: userFCMUpdateModel);
    if(resp.data==null || resp.data==false || !resp.success) throw Exception("Fail to update User FCM Token");
    return resp.data!;
  }
}
