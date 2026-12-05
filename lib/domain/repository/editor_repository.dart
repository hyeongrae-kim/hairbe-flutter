import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:hairbe_front/domain/model/editor_request_image_create_model.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/domain/model/editor_request_result_response_model.dart';
import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';

abstract interface class EditorRepository {
  Future<String> saveOriginalImageToLocal(Uint8List rawData);

  Future<void> saveResultImageToLocal(Uint8List rawData, String imgName);

  String getOriginalImagePath(String imgName);

  String getResultImagePath(String imgName);

  Future<int> countFaces(File image);

  /// 사진을 읽지 못하면 null을 반환한다.
  Future<({Uint8List bytes, Size size})?> compressOriginalImage(File image, Size imageSize);

  Future<bool> saveImageToGallery(Uint8List rawData);

  Future<List<EditorThumbnailModel>> getHairStyleThumbnailList(String gender, String language);

  Future<int> requestCreateWomanHairImage(EditorRequestImageCreateModel editorRequestImageCreateModel);

  Future<String> getOriginalImageUploadUrl(String gender, String imageName);

  Future<void> uploadImageToRemoteStorage(File image, String url);

  Future<List<EditorRequestModel>> getEditorRequestList(String userName);

  Future<EditorRequestResultResponseModel> getEditorRequestResultImages(String imageName);

  Future<Uint8List> downloadImageFromUrl(String url);

  Future<String> validateImage(File file);

  Future<bool> deleteEditorRequest(String imageName);

  List<String> getFreeHairStyles();

  List<String> getFreePreviewNames();
}
