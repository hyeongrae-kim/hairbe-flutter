import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/env/build_config.dart';
import 'package:yaml/yaml.dart';

final appInfoLocalDataSourceProvider = Provider((ref) {
  // 이게맞나?
  BuildConfig env = BuildConfig.instance;
  return AppInfoLocalDataSource._(env);
});

class AppInfoLocalDataSource {
  final BuildConfig env;

  AppInfoLocalDataSource._(this.env);

  String get deviceLnCode => Platform.localeName.split('_')[0];

  BuildConfigType get deviceBuildType => env.getType();

  Future<String> getCurrentVersion() async {
    final yamlValue = await rootBundle.loadString("pubspec.yaml");
    final yaml = loadYaml(yamlValue);
    String currentVersion = yaml['version'];
    if (currentVersion.isEmpty) throw Exception('Fail to get app current version');
    return currentVersion;
  }
}
