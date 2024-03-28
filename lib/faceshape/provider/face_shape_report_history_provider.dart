import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/faceshape/repository/face_shape_repository_impl.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:intl/intl.dart';


final faceShapeReportHistoryProvider = StateNotifierProvider.autoDispose((ref) {
  final userRepositoryImpl = ref.watch(userRepositoryImplProvider);
  final faceShapeRepositoryImpl = ref.watch(faceShapeRepositoryProvider);
  return FaceShapeReportHistoryNotifier(
    faceShapeRepositoryImpl: faceShapeRepositoryImpl,
    userRepositoryImpl: userRepositoryImpl,
  )..getFaceShapeReportHistory();
});

class FaceShapeReportHistoryNotifier extends StateNotifier<ModelBase> {
  final FaceShapeRepositoryImpl faceShapeRepositoryImpl;
  final UserRepositoryImpl userRepositoryImpl;

  FaceShapeReportHistoryNotifier({
    required this.faceShapeRepositoryImpl,
    required this.userRepositoryImpl,
  }) : super(ModelLoading());

  Future<void> getFaceShapeReportHistory() async {
    state = ModelLoading();
    try {
      String? uuid = await userRepositoryImpl.getLocalUserUuid();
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
