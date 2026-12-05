import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/network/dio.dart';
import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/env/build_config.dart';
import 'package:hairbe_front/domain/model/faceshape/face_report_data_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_create_request_model.dart';
import 'package:hairbe_front/domain/model/faceshape/face_shape_report_history_model.dart';
import 'package:retrofit/retrofit.dart';

part 'report_remote_datasource.g.dart';

final reportRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final remoteDataSource = ReportRemoteDataSource(dio, baseUrl: '${BuildConfig.instance.getScheme()}${BuildConfig.instance.getHost()}/report');

  return remoteDataSource;
});

@RestApi()
abstract class ReportRemoteDataSource {
  factory ReportRemoteDataSource(Dio dio, {String baseUrl}) = _ReportRemoteDataSource;

  @POST('/create')
  Future<Model<FaceReportDataModel?>> createReport({
    @Body() required ReportCreateRequestModel reportCreateRequest,
  });

  @GET('')
  Future<Model<FaceReportDataModel?>> getPreviousReport({
    @Query("username") required String username,
    @Query("faceAnalysisReportId") required int faceAnalysisReportId,
  });

  @GET('/{username}')
  Future<Model<List<FaceShapeReportHistoryModel>?>> getUserFaceHistory({
    @Path() required String username,
  });
}
