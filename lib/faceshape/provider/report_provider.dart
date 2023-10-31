import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/faceshape/model/report_create_request_model.dart';
import 'package:hairbe_front/faceshape/repository/report_repository.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final reportProvider = StateNotifierProvider((ref) {
  final reportRepository = ref.watch(reportRepositoryProvider);
  final notifier = ReportStateNotifier(
    reportRepository: reportRepository,
    ref: ref,
  );

  return notifier;
});

class ReportStateNotifier extends StateNotifier<ModelBase> {
  final ReportRepository reportRepository;
  final Ref ref;

  ReportStateNotifier({
    required this.reportRepository,
    required this.ref,
  }) : super(ModelLoading());

  createReport(int id) async {
    try {
      state = ModelLoading();
      SharedPreferences pref = await ref.read(prefProvider);
      await pref.reload();
      String? username = pref.getString(USER_NAME_KEY);
      if (username == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      ReportCreateRequestModel reportCreateRequest = ReportCreateRequestModel(
        username: username,
        analysisFaceId: id,
      );
      final resp = await reportRepository.createReport(reportCreateRequest: reportCreateRequest);
      // print(resp.data);

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }

  getPreviousReport(int faceAnalysisReportId) async {
    try {
      state = ModelLoading();
      SharedPreferences pref = await ref.read(prefProvider);
      await pref.reload();
      String? username = pref.getString(USER_NAME_KEY);
      if (username == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      final resp = await reportRepository.getPreviousReport(
        username: username,
        faceAnalysisReportId: faceAnalysisReportId,
      );

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }
}
