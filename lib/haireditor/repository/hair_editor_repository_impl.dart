import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/haireditor/datasource/hair_editor_local_data_source.dart';
import 'package:hairbe_front/haireditor/datasource/hair_editor_remote_data_source.dart';
import 'package:hairbe_front/haireditor/datasource/hair_editor_image_remote_data_source.dart';
import 'package:hairbe_front/haireditor/model/editor_thumbnail_model.dart';

import '../model/hair_editor_upload_url_model.dart';

final hairEditorRepositoryImplProvider = Provider((ref) {
  final hairEditorRemoteDataSource = ref.watch(hairEditorRemoteDataSourceProvider);
  final hairEditorImageRemoteDataSource = ref.watch(hairEditorImageRemoteDataSourceProvider);
  final hairEditorLocalDataSource = ref.watch(hairEditorLocalDataSourceProvider);

  return HairEditorRepositoryImpl._(
    hairEditorRemoteDataSource,
    hairEditorImageRemoteDataSource,
    hairEditorLocalDataSource,
  );
});

class HairEditorRepositoryImpl {
  final HairEditorRemoteDataSource hairEditorRemoteDataSource;
  final HairEditorImageRemoteDataSource hairEditorImageRemoteDataSource;
  final HairEditorLocalDataSource hairEditorLocalDataSource;

  HairEditorRepositoryImpl._(
    this.hairEditorRemoteDataSource,
    this.hairEditorImageRemoteDataSource,
    this.hairEditorLocalDataSource,
  );

  final String _remoteDataSourceErrorMsg = 'Fail to get data from server';

  /// Remote DataSource
  Future<List<HairEditorUploadUrlModel>> getImgUploadUrls(String imgName, String part) async {
    final resp = await hairEditorRemoteDataSource.getImgUploadAuthorization(imgName: imgName, part: part);
    if(resp.data==null || !resp.success || resp.error!=null) throw Exception(_remoteDataSourceErrorMsg);
    return resp.data!;
  }
  Future<bool> hasCompleteImg(String imgName, String part)async{
    final resp = await hairEditorRemoteDataSource.getResultImgExist(imgName: imgName, part: part);
    if(resp.data==null || !resp.success || resp.error!=null) throw Exception(_remoteDataSourceErrorMsg);
    return resp.data!;
  }
  Future<String> getResultImgUrlFromServer(String imgName, String part) async {
    final resp = await hairEditorRemoteDataSource.getResultImg(imgName: imgName, part: part);
    if(resp.data==null || !resp.success || resp.error!=null) throw Exception(_remoteDataSourceErrorMsg);
    return resp.data!;
  }
  Future<List<EditorThumbnailModel>> getHairStyleThumbnailList(String gender, String language) async {
    final resp = await hairEditorRemoteDataSource.getEditorThumbnailImagePath(gender: gender, language: language);
    if(resp.data==null || !resp.success || resp.error!=null) throw Exception(_remoteDataSourceErrorMsg);
    return resp.data!;
  }


  /// Image Remote DataSource
  Future<void> uploadImageToServer(String url, File image) async {
    final resp = await hairEditorImageRemoteDataSource.uploadImageToS3(url, image);
    if (!resp) throw Exception('Fail to upload image to server');
  }

  Future<Uint8List> downloadImageFromServer(String url) async {
    final resp = await hairEditorImageRemoteDataSource.downloadImageFromS3(url);
    if (resp == null) throw Exception('Fail to download image from server');
    return resp;
  }


  /// Local DataSource
  String? getEditorImageName() => hairEditorLocalDataSource.getEditorImageName();

  String? getEditorImagePartType() => hairEditorLocalDataSource.getEditorImagePartType();

  bool? getEditorImageUpdate() => hairEditorLocalDataSource.getEditorImageUpdate();

  String? getEditorImageCompletionTime() => hairEditorLocalDataSource.getEditorImageCompletionTime();

  Future<void> setEditorImageLocalValues({
    required String name,
    required String part,
    required bool update,
    required String time,
  }) async {
    await Future.wait([
      hairEditorLocalDataSource.setEditorImageName(name),
      hairEditorLocalDataSource.setEditorImagePartType(part),
      hairEditorLocalDataSource.setEditorImageUpdate(update),
      hairEditorLocalDataSource.setEditorImageCompletionTime(time),
    ]);
  }

  Future<void> setEditorImageUpdate(bool update) async => hairEditorLocalDataSource.setEditorImageUpdate(update);

  Future<void> removeEditorImageLocalValues() async {
    await Future.wait([
      hairEditorLocalDataSource.removeEditorImageName(),
      hairEditorLocalDataSource.removeEditorImagePartType(),
      hairEditorLocalDataSource.removeEditorImageUpdate(),
      hairEditorLocalDataSource.removeEditorImageCompletionTime(),
    ]);
  }

  Future<void> saveDataToLocalTempDir(String dirPath, String fileName, Uint8List data) async {
    return await hairEditorLocalDataSource.saveDataToTempDir(dirPath, fileName, data);
  }
  Future<void> saveDataToLocalAppDir(String dirPath, String fileName, Uint8List data) async {
    return await hairEditorLocalDataSource.saveDataToAppDir(dirPath, fileName, data);
  }
}
