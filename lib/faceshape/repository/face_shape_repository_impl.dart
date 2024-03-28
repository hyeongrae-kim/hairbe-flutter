import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/faceshape/datasource/face_analysis_remote_data_source.dart';
import 'package:hairbe_front/faceshape/datasource/report_remote_data_source.dart';

import '../model/face_shape_report_history_model.dart';

final faceShapeRepositoryProvider = Provider((ref) {
  FaceAnalysisRemoteDataSource faceAnalysisRemoteDataSource = ref.watch(faceAnalysisRemoteDataSourceProvider);
  ReportRemoteDataSource reportRemoteDataSource = ref.watch(reportRemoteDataSourceProvider);

  return FaceShapeRepositoryImpl._(
    faceAnalysisRemoteDataSource,
    reportRemoteDataSource,
  );
});

class FaceShapeRepositoryImpl {
  final FaceAnalysisRemoteDataSource faceAnalysisRemoteDataSource;
  final ReportRemoteDataSource reportRemoteDataSource;

  FaceShapeRepositoryImpl._(
    this.faceAnalysisRemoteDataSource,
    this.reportRemoteDataSource,
  );

  Future<Model<List<FaceShapeReportHistoryModel>?>> getUserFaceHistory(String uuid) async {
    return await reportRemoteDataSource.getUserFaceHistory(username: uuid);
  }
}
