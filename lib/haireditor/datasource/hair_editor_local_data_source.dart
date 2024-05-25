import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;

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

  String? getOriginalImagePath(){
    String? imageName = sharedPreferences.getString(editorImageNameKey);
    if(imageName==null) return null;

    return '${tempDirectory.path}/$EDITOR_IMAGE_DIR_NAME/${imageName}_originImg.png';
  }

  String? getBeforeImagePath(){
    String? imageName = sharedPreferences.getString(editorImageNameKey);
    if(imageName==null) return null;

    return '${tempDirectory.path}/$EDITOR_IMAGE_DIR_NAME/${imageName}_beforeImg.png';
  }

  String getResultImagePath(){
    return '${appDirectory.path}/ResultImages/resultImg.png';
  }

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

  Future<bool> saveWatermarkImgToResultDir(Uint8List data) async {
    try{
      final Uint8List userImgCompressData = await FlutterImageCompress.compressWithList(
        data,
        minHeight: IMG_RESIZE_SIZE,
        minWidth: IMG_RESIZE_SIZE,
        quality: 100,
      );
      String dirPath = '${appDirectory.path}/ResultImages';
      String imgPath = '${appDirectory.path}/ResultImages/resultImg.png';
      if(!Directory(dirPath).existsSync()) await Directory(dirPath).create();

      imageCache.clear();
      if(!File(imgPath).existsSync()) await File(imgPath).create();
      File file = File(imgPath);

      // result image 변환
      img.Image? resultImg = img.decodeImage(userImgCompressData);
      if(resultImg==null) return false;

      // watermark image 변환
      final byteData = await rootBundle.load('asset/img/result_image_watermark.png');
      img.Image? watermarkMemory = img.decodeImage(byteData.buffer.asUint8List());
      if(watermarkMemory==null) return false;

      img.compositeImage(resultImg, watermarkMemory);
      final watermarkImgRawData = img.encodePng(resultImg);

      await file.writeAsBytes(watermarkImgRawData, mode: FileMode.writeOnly);
      return true;
    } catch(e){
      return false;
    }
  }
}
