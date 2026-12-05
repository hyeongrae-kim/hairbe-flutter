import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/domain/repository/face_shape_repository.dart';
import 'package:hairbe_front/domain/repository/user_repository.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_state.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_provider.dart';
import 'package:intl/intl.dart';

final faceAnalysisProvider = StateNotifierProvider((ref) {
  final faceShapeRepository = ref.watch(faceShapeRepositoryProvider);
  final userRepository = ref.watch(userRepositoryProvider);
  final faceFromUser = ref.watch(faceFromUserProvider);
  final notifier = FaceAnalysisStateNotifier(
    faceShapeRepository: faceShapeRepository,
    userRepository: userRepository,
    faceFromUser: faceFromUser,
  );

  return notifier;
});

class FaceAnalysisStateNotifier extends StateNotifier<ModelBase> {
  final FaceShapeRepository faceShapeRepository;
  final UserRepository userRepository;
  final FaceFromUser? faceFromUser;

  FaceAnalysisStateNotifier({
    required this.faceShapeRepository,
    required this.userRepository,
    required this.faceFromUser,
  }) : super(ModelLoading());

  Future<int>requestFaceAnalysisId() async {
    state = ModelLoading();
    int faceAnalysisId;
    try {
      String? username = userRepository.getLocalUserUuid();

      if (faceFromUser == null ||
          faceFromUser!.chin == null ||
          faceFromUser!.originalImageFile == null ||
          faceFromUser!.cheek == null ||
          username == null) {
        state = ModelError(message: Intl.message('errorMsgReportUserInfo'));
        return -1;
      }

      final resp = await faceShapeRepository.requestFaceAnalysis(
        image: faceFromUser!.originalImageFile!,
        username: username,
        cheekbone: faceFromUser!.cheek!.toString(),
        jawShape: faceFromUser!.chin!.name,
      );
      if (resp.data == null) {
        state = ModelError(message: Intl.message('errorMsgReportCamera'));
        return -1;
      }
      faceAnalysisId = resp.data!.id;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgReportCamera'));
      return -1;
    }
    await getFaceAnalysisPhoto(faceAnalysisId);

    return faceAnalysisId;
  }

  getFaceAnalysisPhoto(int id) async {
    state = ModelLoading();
    try {
      final resp = await faceShapeRepository.getAnalysisPhoto(id);

      if(resp.data==null || resp.success==false){
        state = ModelError(message: Intl.message('errorMsgServerDefault'));
        return;
      }
      state = resp;

    } catch(e){
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }
}
