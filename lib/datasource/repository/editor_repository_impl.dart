import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/datasource/datasource/editor_image_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/editor_local_datasource.dart';
import 'package:hairbe_front/datasource/datasource/editor_remote_datasource.dart';
import 'package:hairbe_front/domain/model/editor_request_image_create_model.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/domain/model/editor_request_result_response_model.dart';
import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';

final editorRepositoryProvider = Provider<EditorRepository>((ref) {
  EditorLocalDataSource editorLocalDataSource = ref.watch(editorLocalDataSourceProvider);
  EditorRemoteDataSource editorRemoteDataSource = ref.watch(editorRemoteDataSourceProvider);
  EditorImageRemoteDataSource editorImageRemoteDataSource = ref.watch(editorImageRemoteDataSourceProvider);
  FirebaseRemoteConfig firebaseRemoteConfig = ref.watch(firebaseRemoteConfigProvider).requireValue;
  return EditorRepositoryImpl._(editorLocalDataSource, editorRemoteDataSource, editorImageRemoteDataSource, firebaseRemoteConfig);
});

class EditorRepositoryImpl implements EditorRepository {
  final EditorLocalDataSource _editorLocalDataSource;
  final EditorRemoteDataSource _editorRemoteDataSource;
  final EditorImageRemoteDataSource _editorImageRemoteDataSource;
  final FirebaseRemoteConfig _firebaseRemoteConfig;

  EditorRepositoryImpl._(this._editorLocalDataSource, this._editorRemoteDataSource, this._editorImageRemoteDataSource, this._firebaseRemoteConfig);

  @override
  String getOriginalImagePath(String imgName) => _editorLocalDataSource.getOriginalImagePath(imgName);

  @override
  String getResultImagePath(String imgName) => _editorLocalDataSource.getResultImagePath(imgName);

  @override
  Future<String> saveOriginalImageToLocal(Uint8List rawData) async => await _editorLocalDataSource.saveOriginalImage(rawData);

  @override
  Future<void> saveResultImageToLocal(Uint8List rawData, String imgName) async => await _editorLocalDataSource.saveResultImage(rawData, imgName);

  @override
  Future<List<EditorThumbnailModel>> getHairStyleThumbnailList(String gender, String language) async {
    final resp = await _editorRemoteDataSource.getEditorThumbnailImagePath(gender: gender, language: language);
    if (resp.data == null || resp.success == false) {
      throw Exception("server error");
    }
    return resp.data!;
  }

  @override
  Future<int> requestCreateWomanHairImage(EditorRequestImageCreateModel editorRequestImageCreateModel) async {
    final resp = await _editorRemoteDataSource.requestCreateWomanHairImage(editorRequestImageCreateModel: editorRequestImageCreateModel);
    if (resp.data == null || resp.success == false) {
      throw Exception("server error");
    }
    return resp.data!;
  }

  @override
  Future<String> getOriginalImageUploadUrl(String gender, String imageName) async {
    final resp = await _editorRemoteDataSource.getOriginalImageUploadUrl(imgName: imageName, gender: gender);
    if (resp.data == null || resp.success == false) {
      throw Exception("server error");
    }
    return resp.data!.presignedUrl;
  }

  @override
  Future<void> uploadImageToRemoteStorage(File image, String url) async {
    await _editorImageRemoteDataSource.uploadImageToRemoteStorage(url, image);
  }

  @override
  Future<EditorRequestResultResponseModel> getEditorRequestResultImages(String imageName) async {
    final resp = await _editorRemoteDataSource.getEditorRequestResult(imgName: imageName);
    if (resp.success == false || resp.data == null) {
      throw Exception("server error");
    }
    return resp.data!;
  }

  @override
  Future<List<EditorRequestModel>> getEditorRequestList(String userName) async {
    final resp = await _editorRemoteDataSource.getEditorRequestList(userName: userName);
    if (resp.success == false || resp.data == null) {
      throw Exception("server error");
    }
    return resp.data!;
  }

  @override
  Future<Uint8List> downloadImageFromUrl(String url) async {
    return await _editorImageRemoteDataSource.downloadImageFromRemoteStorage(url);
  }

  @override
  Future<String> validateImage(File file) async {
    final resp = await _editorRemoteDataSource.validateImage(file: file);
    if (resp.success == false || resp.data == null) {
      throw Exception("server error");
    }
    return resp.data!;
  }

  @override
  Future<bool> deleteEditorRequest(String imageName) async {
    final resp = await _editorRemoteDataSource.deleteEditorRequestResult(imageName: imageName);
    if (resp.success == false || resp.data == null) {
      throw Exception("server error");
    }
    return resp.data!;
  }

  // Todo: firebaseRemoteConfig 데이터를 어디서 받아와야하지..?
  @override
  List<String> getFreeHairStyles() {
    final resp = _firebaseRemoteConfig.getString("free_generated_hair");
    if(resp.isEmpty) throw Exception("Firebase remote config error");
    final respJson = json.decode(resp);
    List<dynamic> style = respJson['style'];
    return style.map((e) => e.toString()).toList();
  }

  @override
  List<String> getFreePreviewNames() {
    final resp = _firebaseRemoteConfig.getString("free_preview_names");
    if(resp.isEmpty) throw Exception("Firebase remote config error");
    final respJson = json.decode(resp);
    List<dynamic> style = respJson['names'];
    return style.map((e) => e.toString()).toList();
  }
}
