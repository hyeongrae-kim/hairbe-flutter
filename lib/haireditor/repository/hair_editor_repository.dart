import 'dart:io';

import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_response_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_upload_url_model.dart';
import 'package:retrofit/retrofit.dart';
import 'package:http_parser/http_parser.dart';

import '../../common/dio/dio.dart';
import '../../common/model/base_model.dart';

part 'hair_editor_repository.g.dart';

final hairEditorRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final repository = HairEditorRepository(dio, baseUrl: 'http://${Env.instance.getHost()}');

  return repository;
});

@RestApi()
abstract class HairEditorRepository {
  factory HairEditorRepository(Dio dio, {String baseUrl}) = _HairEditorRepository;

  /// 사용안함
  @POST('/api/v2/HairEditTool/bang')
  @MultiPart()
  Future<Model<HairEditorResponseModel?>> getCompositeBangImg({
    @Part(contentType: "image/jpg") required File originalImg,
    @Part(contentType: "image/jpg") required File cannyImg,
    @Part(contentType: "image/jpg") required File maskImg,
  });

  @GET('/api/v1/HairEditTool/presignUploadUrls')
  Future<Model<List<HairEditorUploadUrlModel>?>> getImgUploadAuthorization({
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
}
