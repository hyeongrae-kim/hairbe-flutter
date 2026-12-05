import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/domain/model/faceshape/report_create_request_model.dart';
import 'package:hairbe_front/domain/repository/face_shape_repository.dart';
import 'package:hairbe_front/domain/repository/user_repository.dart';
import 'package:intl/intl.dart';

final reportProvider = StateNotifierProvider((ref) {
  final faceShapeRepository = ref.watch(faceShapeRepositoryProvider);
  final userRepository = ref.watch(userRepositoryProvider);
  final notifier = ReportStateNotifier(
    faceShapeRepository: faceShapeRepository,
    userRepository: userRepository,
  );

  return notifier;
});

class ReportStateNotifier extends StateNotifier<ModelBase> {
  final FaceShapeRepository faceShapeRepository;
  final UserRepository userRepository;

  ReportStateNotifier({
    required this.faceShapeRepository,
    required this.userRepository,
  }) : super(ModelLoading());

  createReport(int id) async {
    try {
      state = ModelLoading();
      String? username = userRepository.getLocalUserUuid();
      if (username == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      ReportCreateRequestModel reportCreateRequest = ReportCreateRequestModel(
        username: username,
        analysisFaceId: id,
      );
      final resp = await faceShapeRepository.createReport(reportCreateRequest);
      // print(resp.data);

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }

  getPreviousReport(int faceAnalysisReportId) async {
    try {
      state = ModelLoading();
      String? username = userRepository.getLocalUserUuid();
      if (username == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      final resp = await faceShapeRepository.getPreviousReport(
        username: username,
        faceAnalysisReportId: faceAnalysisReportId,
      );

      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }
}
