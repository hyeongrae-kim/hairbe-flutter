import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final tempDirProvider = FutureProvider<Directory>((ref) async {
  return getTemporaryDirectory();
});

final appDirProvider = FutureProvider<Directory>((ref) async {
  return getApplicationDocumentsDirectory();
});

final firebaseRemoteConfigProvider = FutureProvider<FirebaseRemoteConfig>((ref) async {
  final FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
  await firebaseRemoteConfig.setConfigSettings(RemoteConfigSettings(
    fetchTimeout: const Duration(minutes: 1), // network connecting timeout
    minimumFetchInterval: const Duration(minutes: 1), // remote config 값 요청 간격
  ));
  final bool fetchResult = await firebaseRemoteConfig.fetchAndActivate();
  if(!fetchResult) throw Exception("Fail to fetch remote config info");
  return firebaseRemoteConfig;
});