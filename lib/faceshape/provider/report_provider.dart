import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/faceshape/model/report_create_request_model.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datasource/report_remote_data_source.dart';

final reportProvider = StateNotifierProvider((ref) {
  final reportService = ref.watch(reportRemoteDataSourceProvider);
  final notifier = ReportStateNotifier(
    reportService: reportService,
    ref: ref,
  );

  return notifier;
});

class ReportStateNotifier extends StateNotifier<ModelBase> {
  final ReportRemoteDataSource reportService;
  final Ref ref;

  ReportStateNotifier({
    required this.reportService,
    required this.ref,
  }) : super(ModelLoading());

  createReport(int id) async {
    try {
      state = ModelLoading();
      SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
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
      final resp = await reportService.createReport(reportCreateRequest: reportCreateRequest);
      // print(resp.data);

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }

  getPreviousReport(int faceAnalysisReportId) async {
    try {
      state = ModelLoading();
      SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
      await pref.reload();
      String? username = pref.getString(USER_NAME_KEY);
      if (username == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      final resp = await reportService.getPreviousReport(
        username: username,
        faceAnalysisReportId: faceAnalysisReportId,
      );

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }
}
