import 'dart:io';

import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/domain/model/faceshape/analysis_photo_model.dart';
import 'package:hairbe_front/domain/model/faceshape/face_report_data_model.dart';
import 'package:hairbe_front/domain/model/faceshape/face_shape_report_history_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_create_request_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_id_model.dart';

abstract interface class FaceShapeRepository {
  /// 얼굴 사진과 사용자가 고른 광대, 턱 모양으로 분석을 요청한다. 응답으로 분석 id가 온다.
  Future<Model<ReportIdModel?>> requestFaceAnalysis({
    required File image,
    required String username,
    required String cheekbone,
    required String jawShape,
  });

  /// 분석에 쓰인 얼굴 비율과 기준점
  Future<Model<AnalysisPhotoModel?>> getAnalysisPhoto(int faceAnalysisId);

  Future<Model<FaceReportDataModel?>> createReport(ReportCreateRequestModel reportCreateRequest);

  Future<Model<FaceReportDataModel?>> getPreviousReport({
    required String username,
    required int faceAnalysisReportId,
  });

  Future<Model<List<FaceShapeReportHistoryModel>?>> getUserFaceHistory(String uuid);
}
