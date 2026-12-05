import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_create_request_model.dart';
import 'package:intl/intl.dart';

final reportProvider = NotifierProvider<ReportNotifier, ModelBase>(ReportNotifier.new);

class ReportNotifier extends Notifier<ModelBase> {
  @override
  ModelBase build() => ModelLoading();

  createReport(int id) async {
    try {
      state = ModelLoading();
      String? username = ref.read(userRepositoryProvider).getLocalUserUuid();
      if (username == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      ReportCreateRequestModel reportCreateRequest = ReportCreateRequestModel(
        username: username,
        analysisFaceId: id,
      );
      final resp = await ref.read(faceShapeRepositoryProvider).createReport(reportCreateRequest);
      // print(resp.data);

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }

  getPreviousReport(int faceAnalysisReportId) async {
    try {
      state = ModelLoading();
      String? username = ref.read(userRepositoryProvider).getLocalUserUuid();
      if (username == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      final resp = await ref.read(faceShapeRepositoryProvider).getPreviousReport(
        username: username,
        faceAnalysisReportId: faceAnalysisReportId,
      );

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }
}
