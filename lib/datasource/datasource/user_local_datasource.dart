import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/core/storage/storages.dart';

final userLocalDataSourceProvider = Provider((ref) {
  SharedPreferences sharedPreferences = ref.watch(sharedPreferencesProvider).requireValue;
  DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
  return UserLocalDataSource._(sharedPreferences, deviceInfoPlugin);
});

class UserLocalDataSource {
  final SharedPreferences _sharedPreferences;
  final DeviceInfoPlugin _deviceInfo;

  UserLocalDataSource._(this._sharedPreferences, this._deviceInfo);

  final String errorMsg = 'Fail to set user token to local db';

  String? getUserId() => _sharedPreferences.getString(USER_NAME_KEY);

  String? getUserToken() => _sharedPreferences.getString(FCM_TOKEN_KEY);

  String? getUserPaymentId() => _sharedPreferences.getString("paymentId");

  Future<int> getUserOsVersion() async {
    if(Platform.isAndroid){
      final AndroidDeviceInfo androidDeviceInfo = await _deviceInfo.androidInfo;
      String releaseVersion = androidDeviceInfo.version.release;
      final int dotIndex = releaseVersion.indexOf('.');
      if (dotIndex == -1) {
        return int.parse(releaseVersion);
      } else {
        return int.parse(releaseVersion.substring(0, dotIndex));
      }
    } else{
      final IosDeviceInfo iosDeviceInfo = await _deviceInfo.iosInfo;
      String releaseVersion = iosDeviceInfo.systemVersion;
      final int dotIndex = releaseVersion.indexOf('.');
      if (dotIndex == -1) {
        return int.parse(releaseVersion);
      } else {
        return int.parse(releaseVersion.substring(0, dotIndex));
      }
    }
  }

  Future<void> setUserToken(String token) async {
    final resp = await _sharedPreferences.setString(FCM_TOKEN_KEY, token);
    if (!resp) throw (errorMsg);
    await _sharedPreferences.reload();
  }

  Future<void> setUserUuid(String uuid) async {
    final resp = await _sharedPreferences.setString(USER_NAME_KEY, uuid);
    if (!resp) throw (errorMsg);
    await _sharedPreferences.reload();
  }

  Future<void> setUserPaymentId(String paymentId) async {
    final resp = await _sharedPreferences.setString("paymentId", paymentId);
    if (!resp) throw (errorMsg);
    await _sharedPreferences.reload();
  }
}
