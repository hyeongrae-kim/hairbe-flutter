import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:shared_preferences/shared_preferences.dart';

final hairEditorLocalDataSourceProvider = Provider((ref) {
  final sharedPreferences = ref.watch(sharedPreferencesProvider).requireValue;
  final tempDirectory = ref.watch(tempDirProvider).requireValue;
  final appDirectory = ref.watch(appDirProvider).requireValue;

  return HairEditorLocalDataSource._(sharedPreferences, tempDirectory, appDirectory);
});

class HairEditorLocalDataSource {
  final SharedPreferences sharedPreferences;
  final Directory tempDirectory;
  final Directory appDirectory;

  HairEditorLocalDataSource._(this.sharedPreferences, this.tempDirectory, this.appDirectory);

  // keys
  final String editorImageNameKey = 'image_name';
  final String editorImagePartTypeKey = 'part';
  final String editorImageUpdateKey = 'image_updated';
  final String editorImageCompletionTimeKey = 'completion_time';
  final String menEditorDialogDateKey= 'editor_dialog_date';
  // error msg
  final String localDataSourceErrorMessage = 'Fail to set value to Local Database';

  String? getEditorImageName() => sharedPreferences.getString(editorImageNameKey);

  String? getEditorImagePartType() => sharedPreferences.getString(editorImagePartTypeKey);

  bool? getEditorImageUpdate() => sharedPreferences.getBool(editorImageUpdateKey);

  String? getEditorImageCompletionTime() => sharedPreferences.getString(editorImageCompletionTimeKey);

  String? getMenEditorDialogDate() => sharedPreferences.getString(menEditorDialogDateKey);

  Future<void> setEditorImageName(String name) async {
    final resp = await sharedPreferences.setString(editorImageNameKey, name);
    if (!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }

  Future<void> setEditorImagePartType(String partType) async {
    final resp = await sharedPreferences.setString(editorImagePartTypeKey, partType);
    if (!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }

  Future<void> setEditorImageUpdate(bool update) async {
    final resp = await sharedPreferences.setBool(editorImageUpdateKey, update);
    if (!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }

  Future<void> setEditorImageCompletionTime(String time) async {
    final resp = await sharedPreferences.setString(editorImageCompletionTimeKey, time);
    if (!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }

  Future<void> removeEditorImageName() async {
    final resp = await sharedPreferences.remove(editorImageNameKey);
    if(!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }
  Future<void> removeEditorImagePartType() async {
    final resp = await sharedPreferences.remove(editorImagePartTypeKey);
    if(!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }
  Future<void> removeEditorImageUpdate() async {
    final resp = await sharedPreferences.remove(editorImageUpdateKey);
    if(!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }
  Future<void> removeEditorImageCompletionTime() async {
    final resp = await sharedPreferences.remove(editorImageCompletionTimeKey);
    if(!resp) throw Exception(localDataSourceErrorMessage);
    await sharedPreferences.reload();
  }

  Future<void> saveDataToTempDir(String dirPath, String fileName, Uint8List data) async {
    String fileDirPath = '${tempDirectory.path}/$dirPath';
    String filePath = '$fileDirPath/$fileName';
    if(!Directory(fileDirPath).existsSync()) await Directory(dirPath).create();
    File(filePath).writeAsBytesSync(data, flush: true);
  }

  Future<void> saveDataToAppDir(String dirPath, String fileName, Uint8List data) async {
    String fileDirPath = '${appDirectory.path}/$dirPath';
    String filePath = '$fileDirPath/$fileName';
    if(!Directory(fileDirPath).existsSync()) await Directory(dirPath).create();
    File(filePath).writeAsBytes(data, flush: true);
  }
}
