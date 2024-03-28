import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/const/default_values.dart';
import '../../common/storages/storages.dart';

final userLocalDataSourceProvider = Provider((ref) {
  SharedPreferences sharedPreferences = ref.watch(sharedPreferencesProvider).requireValue;
  return UserLocalDataSource._(sharedPreferences);
});

class UserLocalDataSource {
  final SharedPreferences _sharedPreferences;

  UserLocalDataSource._(this._sharedPreferences);

  Future<String?> getUserId() async {
    await _sharedPreferences.reload();
    return _sharedPreferences.getString(USER_NAME_KEY);
  }

  Future<String?> getUserToken() async {
    await _sharedPreferences.reload();
    return _sharedPreferences.getString(FCM_TOKEN_KEY);
  }

  Future<bool> setUserToken(String token) async => await _sharedPreferences.setString(FCM_TOKEN_KEY, token);
  Future<bool> setUserUuid(String uuid) async => await _sharedPreferences.setString(USER_NAME_KEY, uuid);
}