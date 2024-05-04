import 'dart:io';
import 'dart:typed_data';

import 'package:hairbe_front/domain/model/editor_request_image_create_model.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/domain/model/editor_request_result_response_model.dart';
import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';

abstract interface class EditorRepository {
  Future<String> saveOriginalImageToLocal(Uint8List rawData);

  Future<void> saveResultImageToLocal(Uint8List rawData, String imgName);

  String getOriginalImagePath(String imgName);

  String getResultImagePath(String imgName);

  Future<List<EditorThumbnailModel>> getHairStyleThumbnailList(String gender, String language);

  Future<int> requestCreateWomanHairImage(EditorRequestImageCreateModel editorRequestImageCreateModel);

  Future<String> getOriginalImageUploadUrl(String gender, String imageName);

  Future<void> uploadImageToRemoteStorage(File image, String url);

  Future<List<EditorRequestModel>> getEditorRequestList(String userName);

  Future<EditorRequestResultResponseModel> getEditorRequestResultImages(String imageName);

  Future<Uint8List> downloadImageFromUrl(String url);

  Future<String> validateImage(File file);

  Future<bool> deleteEditorRequest(String imageName);
}
