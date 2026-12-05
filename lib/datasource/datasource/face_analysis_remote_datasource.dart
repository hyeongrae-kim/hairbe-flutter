import 'dart:io';

import 'package:hairbe_front/core/network/dio.dart';
import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/env/build_config.dart';
import 'package:hairbe_front/domain/model/faceshape/analysis_photo_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_id_model.dart';
import 'package:http_parser/http_parser.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod/riverpod.dart';

part 'face_analysis_remote_datasource.g.dart';

final faceAnalysisRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final remoteDataSource = FaceAnalysisRemoteDataSource(
    dio,
    baseUrl: '${BuildConfig.instance.getScheme()}${BuildConfig.instance.getHost()}/face',
  );

  return remoteDataSource;
});

@RestApi()
abstract class FaceAnalysisRemoteDataSource {
  factory FaceAnalysisRemoteDataSource(Dio dio, {String baseUrl}) = _FaceAnalysisRemoteDataSource;

  @POST('/analysis')
  @MultiPart()
  Future<Model<ReportIdModel?>> requestPhotoId({
    @Part(contentType: "image/jpg") required File file,
    @Part() required String username,
    @Part() required String cheekbone,
    @Part() required String jawShape,
  });

  @GET('/analysis/{faceAnalysisId}')
  Future<Model<AnalysisPhotoModel?>> getAnalysisPhoto({
    @Path() required int faceAnalysisId,
  });
}
