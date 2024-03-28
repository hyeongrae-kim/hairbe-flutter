import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/datasource/app_info_remote_data_source.dart';
import 'package:hairbe_front/env/Env.dart';

import '../datasource/app_info_local_data_source.dart';

final appInfoRepositoryImplProvider = Provider<AppInfoRepositoryImpl>((ref) {
  AppInfoRemoteDataSource appInfoRemoteDataSource = ref.watch(appInfoRemoteDataSourceProvider);
  AppInfoLocalDataSource appInfoLocalDataSource = ref.watch(appInfoLocalDataSourceProvider);
  return AppInfoRepositoryImpl._(appInfoRemoteDataSource, appInfoLocalDataSource);
});

class AppInfoRepositoryImpl {
  final AppInfoRemoteDataSource appInfoRemoteDataSource;
  final AppInfoLocalDataSource appInfoLocalDataSource;

  AppInfoRepositoryImpl._(
    this.appInfoRemoteDataSource,
    this.appInfoLocalDataSource,
  );

  String get deviceLnCode => appInfoLocalDataSource.deviceLnCode;

  bool get isAndroid => appInfoLocalDataSource.isAndroid;

  BuildType get deviceBuildType => appInfoLocalDataSource.deviceBuildType;

  String getServerRepairMessage() {
    if (deviceLnCode == ENGLISH) {
      return appInfoRemoteDataSource.serverRepairMessageEN;
    } else {
      return appInfoRemoteDataSource.serverRepairMessageKR;
    }
  }

  String getUpdateMessage() {
    if (deviceLnCode == ENGLISH) {
      return appInfoRemoteDataSource.updateMessageEN;
    } else {
      return appInfoRemoteDataSource.updateMessageKR;
    }
  }

  String getLatestVersion() {
    if (isAndroid) {
      return appInfoRemoteDataSource.aosLatestVersion;
    } else {
      return appInfoRemoteDataSource.aosMinVersion;
    }
  }

  String getMinVersion() {
    if (isAndroid) {
      return appInfoRemoteDataSource.aosMinVersion;
    } else {
      return appInfoRemoteDataSource.iosMinVersion;
    }
  }

  Future<String> getCurrentVersion() async {
    return await appInfoLocalDataSource.getCurrentVersion();
  }
}
