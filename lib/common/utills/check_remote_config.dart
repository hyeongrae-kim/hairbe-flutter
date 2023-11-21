import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

import '../const/default_values.dart';


/// Server 점검 및 App version 확인
Future<(bool?, String)> checkRemoteConfig() async {
  final remoteConfig = FirebaseRemoteConfig.instance;
  final SharedPreferences pref = await SharedPreferences.getInstance();
  await pref.reload();
  String? language = pref.getString(LANGUAGE_CODE_KEY);

  try {
    /// 가져오기 간격을 최솟값으로 설정. 상시적으로 새로고침
    await remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(minutes: 1),
      minimumFetchInterval: const Duration(minutes: 10),
    ));

    final resp = await remoteConfig.fetchAndActivate();
    if(resp==false){
      return (null, SERVER_SAFE_MSG);
    }
  } catch(e){
    // 만약 remoteConfig를 제대로 패치 못했더라도 일단 진행
    return (null, SERVER_SAFE_MSG);
  }

  String minAppVersion = Platform.isAndroid ? remoteConfig.getString('min_version') :  remoteConfig.getString('ios_min_version');
  String latestAppVersion = Platform.isAndroid ? remoteConfig.getString('latest_version') : remoteConfig.getString('ios_latest_version');
  String serverRepairMessage = language == ENGLISH ? remoteConfig.getString('server_repair_eng') : remoteConfig.getString('server_repair');


  if (serverRepairMessage != SERVER_SAFE_MSG) {
    return (null, serverRepairMessage);
  }

  final majorMin = int.parse(minAppVersion[0]);
  final minorMin = int.parse(minAppVersion[2]);
  final patchMin = int.parse(minAppVersion[4]);

  final majorLatest = int.parse(latestAppVersion[0]);
  final minorLatest = int.parse(latestAppVersion[2]);
  final patchLatest = int.parse(latestAppVersion[4]);

  String currentVersion = '';
  try {
    var yamlValue = await rootBundle.loadString("pubspec.yaml");
    var yaml = loadYaml(yamlValue);
    currentVersion = yaml['version'];
  } catch (e) {
    return (null, SERVER_SAFE_MSG);
  }

  if (currentVersion.isEmpty) {
    return (null, SERVER_SAFE_MSG);
  }

  final majorCur = int.parse(currentVersion[0]);
  final minorCur = int.parse(currentVersion[2]);
  final patchCur = int.parse(currentVersion[4]);

  /// Force Update 알고리즘
  /// minAppVersion보다 낮으면 force update
  /// latestsAppVersion보다 낮으면 optional update
  if (majorMin > majorCur || (majorMin >= majorCur && minorMin > minorCur) || (majorMin >= majorCur && minorMin >= minorCur && patchMin > patchCur)) {
    /// Force Update
    return (true, SERVER_SAFE_MSG);
  } else if (majorLatest > majorCur || (majorLatest >= majorCur && minorLatest > minorCur|| (majorLatest >= majorCur && minorLatest >= minorCur && patchLatest > patchCur))) {
    /// Update
    return (false, SERVER_SAFE_MSG);
  }

  return (null, SERVER_SAFE_MSG);
}