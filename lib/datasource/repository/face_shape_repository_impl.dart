import 'dart:io';

import 'package:hairbe_front/datasource/datasource/face_analysis_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/report_remote_datasource.dart';
import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/domain/model/faceshape/analysis_photo_model.dart';
import 'package:hairbe_front/domain/model/faceshape/face_report_data_model.dart';
import 'package:hairbe_front/domain/model/faceshape/face_shape_report_history_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_create_request_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_id_model.dart';
import 'package:hairbe_front/domain/repository/face_shape_repository.dart';

class FaceShapeRepositoryImpl implements FaceShapeRepository {
  final FaceAnalysisRemoteDataSource _faceAnalysisRemoteDataSource;
  final ReportRemoteDataSource _reportRemoteDataSource;

  FaceShapeRepositoryImpl(
    this._faceAnalysisRemoteDataSource,
    this._reportRemoteDataSource,
  );

  @override
  Future<Model<ReportIdModel?>> requestFaceAnalysis({
    required File image,
    required String username,
    required String cheekbone,
    required String jawShape,
  }) async {
    return await _faceAnalysisRemoteDataSource.requestPhotoId(
      username: username,
      cheekbone: cheekbone,
      jawShape: jawShape,
      file: image,
    );
  }

  @override
  Future<Model<AnalysisPhotoModel?>> getAnalysisPhoto(int faceAnalysisId) async {
    return await _faceAnalysisRemoteDataSource.getAnalysisPhoto(faceAnalysisId: faceAnalysisId);
  }

  @override
  Future<Model<FaceReportDataModel?>> createReport(ReportCreateRequestModel reportCreateRequest) async {
    return await _reportRemoteDataSource.createReport(reportCreateRequest: reportCreateRequest);
  }

  @override
  Future<Model<FaceReportDataModel?>> getPreviousReport({
    required String username,
    required int faceAnalysisReportId,
  }) async {
    return await _reportRemoteDataSource.getPreviousReport(
      username: username,
      faceAnalysisReportId: faceAnalysisReportId,
    );
  }

  @override
  Future<Model<List<FaceShapeReportHistoryModel>?>> getUserFaceHistory(String uuid) async {
    return await _reportRemoteDataSource.getUserFaceHistory(username: uuid);
  }
}
