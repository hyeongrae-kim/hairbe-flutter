import 'dart:async';

import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/haireditor/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_upload_url_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_woman_request_model.dart';
import 'package:retrofit/retrofit.dart';

import '../../common/dio/dio.dart';
import '../../common/model/base_model.dart';
import '../model/hair_editor_images_model.dart';

part 'hair_editor_remote_data_source.g.dart';

final hairEditorRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final remoteDataSource = HairEditorRemoteDataSource(dio, baseUrl: '${Env.instance.getScheme()}${Env.instance.getHost()}');

  return remoteDataSource;
});

@RestApi()
abstract class HairEditorRemoteDataSource {
  factory HairEditorRemoteDataSource(Dio dio, {String baseUrl}) = _HairEditorRemoteDataSource;

  @GET('/api/v1/HairEditTool/presignUploadUrls')
  Future<Model<List<HairEditorUploadUrlModel>?>> getImgUploadAuthorization({
    @Query('imgName') required String imgName,
    @Query('part') required String part,
  });

  @GET('/api/v1/HairEditTool/presignSingleUploadUrl')
  Future<Model<HairEditorUploadUrlModel>> getSingleImgUploadAuthorization({
    @Query('imgName') required String imgName,
    @Query('part') required String part,
  });

  @GET('/api/v1/HairEditTool/presignDownloadUrl')
  Future<Model<String?>> getResultImg({
    @Query('imgName') required String imgName,
    @Query('part') required String part,
  });

  @GET('/api/v1/HairEditTool/resultImgExist')
  Future<Model<bool?>> getResultImgExist({
    @Query('imgName') required String imgName,
    @Query('part') required String part,
  });

  @POST('/api/v2/HairEditTool/bang')
  Future<Model<int?>> requestBangImgGeneration({
    @Body() required HairEditorRequestModel hairEditorRequest,
  });

  @POST('/api/v1/HairEditTool/bald')
  Future<Model<int?>> requestBaldImgGeneration({
    @Body() required HairEditorRequestModel hairEditorRequest,
  });

  @POST('/api/v1/HairEditTool/full-hair')
  Future<Model<int?>> requestFullHairImgGeneration({
    @Body() required HairEditorRequestModel hairEditorRequest,
  });

  @GET('/api/v3/HairEditTool/getHairImgs')
  Future<Model<List<HairEditorImagesModel>?>> getHairEditorImages({
    @Query('part') required String part,
    @Query('language') required String language,
  });

  @GET('/api/v1/HairEditTool/getHairStickerList')
  Future<Model<List<String>?>> getHairEditorImagesList({
    @Query('part') required String part,
  });

  @GET('/api/v3/HairEditTool/getEditorThumbnails')
  Future<Model<List<EditorThumbnailModel>>> getEditorThumbnailImagePath({
    @Query('gender') required String gender,
    @Query('language') required String language,
  });

  @GET('/api/v3/HairEditTool/presignedOriginImgUploadUrl')
  Future<Model<HairEditorUploadUrlModel>> getOriginalImageUploadUrl({
    @Query('imgName') required String imgName,
    @Query('gender') required String gender,
  });

  @POST('/api/v3/HairEditTool/singleWoman')
  Future<Model<int>> requestSingleWomanHair({
    @Body() required HairEditorWomanRequestModel hairEditorWomanRequestModel,
  });
}
