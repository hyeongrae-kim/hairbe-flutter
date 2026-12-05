import 'dart:io';

import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/domain/model/editor_request_image_create_model.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/domain/model/editor_request_result_response_model.dart';
import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/domain/model/editor_upload_url_model.dart';
import 'package:http_parser/http_parser.dart';
import 'package:retrofit/retrofit.dart';

import 'package:hairbe_front/core/network/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/env/build_config.dart';

part 'editor_remote_datasource.g.dart';

final editorRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final remoteDataSource = EditorRemoteDataSource(dio, baseUrl: '${BuildConfig.instance.getScheme()}${BuildConfig.instance.getHost()}');
  return remoteDataSource;
});

@RestApi()
abstract class EditorRemoteDataSource {
  factory EditorRemoteDataSource(Dio dio, {String baseUrl}) = _EditorRemoteDataSource;

  @POST('/api/v3/HairEditTool/woman')
  Future<Model<int>> requestCreateWomanHairImage({
    @Body() required EditorRequestImageCreateModel editorRequestImageCreateModel,
  });

  @GET('/api/v3/HairEditTool/getEditorThumbnails')
  Future<Model<List<EditorThumbnailModel>>> getEditorThumbnailImagePath({
    @Query('gender') required String gender,
    @Query('language') required String language,
  });

  @GET('/api/v3/HairEditTool/presignedOriginImgUploadUrl')
  Future<Model<EditorUploadUrlModel>> getOriginalImageUploadUrl({
    @Query('imgName') required String imgName,
    @Query('gender') required String gender,
  });

  @GET('/api/v3/HairEditTool/getRequestList')
  Future<Model<List<EditorRequestModel>>> getEditorRequestList({
    @Query('userName') required String userName,
  });

  @GET('/api/v3/HairEditTool/getResultImages')
  Future<Model<EditorRequestResultResponseModel>> getEditorRequestResult({
    @Query('imgName') required String imgName,
  });

  @POST('/api/v3/HairEditTool/validateImage')
  @MultiPart()
  Future<Model<String>> validateImage({
    @Part(contentType: "image/jpeg") required File file,
  });

  @DELETE('/api/v3/HairEditTool/deleteRequest/{imageName}')
  Future<Model<bool>> deleteEditorRequestResult({
    @Path() required String imageName,
  });
}
