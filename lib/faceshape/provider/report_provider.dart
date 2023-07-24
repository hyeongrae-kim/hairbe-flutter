import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/faceshape/model/report_create_request_model.dart';
import 'package:hairbe_front/faceshape/repository/report_repository.dart';

final reportProvider = StateNotifierProvider((ref) {
  final reportRepository = ref.watch(reportRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);
  final notifier = ReportStateNotifier(
    reportRepository: reportRepository,
    storage: storage,
  );

  return notifier;
});

class ReportStateNotifier extends StateNotifier<ModelBase> {
  final ReportRepository reportRepository;
  final FlutterSecureStorage storage;

  ReportStateNotifier({
    required this.reportRepository,
    required this.storage,
  }) : super(ModelLoading());

  createReport(int id) async {
    try {
      String? username = await storage.read(key: "name");
      if (username == null) {
        state = ModelError(message: '유저 정보에 오류가 있습니다.');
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
      state = ModelError(message: '서버에 문제가 발생했어요.');
    }
  }

  getPreviousReport(int faceAnalysisReportId) async {
    try {
      state = ModelLoading();
      String? username = await storage.read(key: "name");
      if (username == null) {
        state = ModelError(message: '유저 정보에 오류가 있습니다.');
        return;
      }

      final resp = await reportRepository.getPreviousReport(
        username: username,
        faceAnalysisReportId: faceAnalysisReportId,
      );

      state = resp;
    } catch (e) {
      state = ModelError(message: '서버에 문제가 발생했어요.');
    }
  }
}
