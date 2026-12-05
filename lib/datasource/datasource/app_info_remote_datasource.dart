import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/storages/storages.dart';

final appInfoRemoteDataSourceProvider = Provider<AppInfoRemoteDataSource>((ref) {
  FirebaseRemoteConfig firebaseRemoteConfig = ref.watch(firebaseRemoteConfigProvider).requireValue;
  return AppInfoRemoteDataSource._(firebaseRemoteConfig);
});

class AppInfoRemoteDataSource {
  final FirebaseRemoteConfig _firebaseRemoteConfig;

  AppInfoRemoteDataSource._(this._firebaseRemoteConfig);

  String get iosMinVersion  => _firebaseRemoteConfig.getString('ios_min_version');
  String get iosLatestVersion => _firebaseRemoteConfig.getString('ios_latest_version');
  String get aosMinVersion => _firebaseRemoteConfig.getString('min_version');
  String get aosLatestVersion => _firebaseRemoteConfig.getString('latest_version');
  String get serverRepairMessageKR => _firebaseRemoteConfig.getString('server_repair');
  String get serverRepairMessageEN => _firebaseRemoteConfig.getString('server_repair_eng');
  String get updateMessageKR => _firebaseRemoteConfig.getString('update_msg_kor');
  String get updateMessageEN => _firebaseRemoteConfig.getString('update_msg_eng');
}
