import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/faceshape/model/face_report_data_model.dart';
import 'package:hairbe_front/faceshape/model/report_create_request_model.dart';
import 'package:hairbe_front/user/model/user_face_history_model.dart';
import 'package:retrofit/retrofit.dart';

part 'report_repository.g.dart';

final reportRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final repository = ReportRepository(dio, baseUrl: 'http://${Env.instance.getHost()}/report');

  return repository;
});

@RestApi()
abstract class ReportRepository {
  factory ReportRepository(Dio dio, {String baseUrl}) = _ReportRepository;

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
  Future<Model<List<UserFaceHistoryModel>?>> getUserFaceHistory({
    @Path() required String username,
  });
}
