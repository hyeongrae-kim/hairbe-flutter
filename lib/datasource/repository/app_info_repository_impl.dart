import 'dart:io';

import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/datasource/datasource/app_info_local_datasource.dart';
import 'package:hairbe_front/datasource/datasource/app_info_remote_datasource.dart';
import 'package:hairbe_front/domain/repository/app_info_repository.dart';
import 'package:hairbe_front/env/build_config.dart';

class AppInfoRepositoryImpl implements AppInfoRepository {
  final AppInfoRemoteDataSource _appInfoRemoteDataSource;
  final AppInfoLocalDataSource _appInfoLocalDataSource;

  AppInfoRepositoryImpl(
    this._appInfoRemoteDataSource,
    this._appInfoLocalDataSource,
  );

  @override
  String get deviceLnCode => _appInfoLocalDataSource.deviceLnCode;

  @override
  bool get isProductionBuild => _appInfoLocalDataSource.deviceBuildType == BuildConfigType.prod;

  @override
  String getServerRepairMessage() {
    if (deviceLnCode == ENGLISH) {
      return _appInfoRemoteDataSource.serverRepairMessageEN;
    } else {
      return _appInfoRemoteDataSource.serverRepairMessageKR;
    }
  }

  @override
  String getUpdateMessage() {
    if (deviceLnCode == ENGLISH) {
      return _appInfoRemoteDataSource.updateMessageEN;
    } else {
      return _appInfoRemoteDataSource.updateMessageKR;
    }
  }

  @override
  String getLatestVersion() {
    if (Platform.isAndroid) {
      return _appInfoRemoteDataSource.aosLatestVersion;
    } else {
      return _appInfoRemoteDataSource.iosLatestVersion;
    }
  }

  @override
  String getMinVersion() {
    if (Platform.isAndroid) {
      return _appInfoRemoteDataSource.aosMinVersion;
    } else {
      return _appInfoRemoteDataSource.iosMinVersion;
    }
  }

  @override
  Future<String> getCurrentVersion() async {
    return await _appInfoLocalDataSource.getCurrentVersion();
  }
}
