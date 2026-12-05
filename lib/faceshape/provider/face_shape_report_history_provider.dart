import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/faceshape/repository/face_shape_repository_impl.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/repository/user_repository.dart';
import 'package:intl/intl.dart';


final faceShapeReportHistoryProvider = StateNotifierProvider.autoDispose((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  final faceShapeRepositoryImpl = ref.watch(faceShapeRepositoryProvider);
  return FaceShapeReportHistoryNotifier(
    faceShapeRepositoryImpl: faceShapeRepositoryImpl,
    userRepository: userRepository,
  )..getFaceShapeReportHistory();
});

class FaceShapeReportHistoryNotifier extends StateNotifier<ModelBase> {
  final FaceShapeRepositoryImpl faceShapeRepositoryImpl;
  final UserRepository userRepository;

  FaceShapeReportHistoryNotifier({
    required this.faceShapeRepositoryImpl,
    required this.userRepository,
  }) : super(ModelLoading());

  Future<void> getFaceShapeReportHistory() async {
    state = ModelLoading();
    try {
      String? uuid = await userRepository.getLocalUserUuid();
      if (uuid == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      state = await faceShapeRepositoryImpl.getUserFaceHistory(uuid);
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }
}
