import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:hairbe_front/domain/repository/face_shape_repository.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_state.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_provider.dart';
import 'package:intl/intl.dart';

final faceAnalysisProvider = NotifierProvider<FaceAnalysisNotifier, ModelBase>(FaceAnalysisNotifier.new);

class FaceAnalysisNotifier extends Notifier<ModelBase> {
  @override
  ModelBase build() {
    // 사용자가 고른 사진, 광대, 턱이 바뀌면 이전 분석 결과를 지운다.
    ref.watch(faceFromUserProvider);
    return ModelLoading();
  }

  Future<int>requestFaceAnalysisId() async {
    final FaceShapeRepository faceShapeRepository = ref.read(faceShapeRepositoryProvider);
    final FaceFromUser faceFromUser = ref.read(faceFromUserProvider);
    state = ModelLoading();
    int faceAnalysisId;
    try {
      String? username = ref.read(userRepositoryProvider).getLocalUserUuid();

      if (faceFromUser.chin == null ||
          faceFromUser.originalImageFile == null ||
          faceFromUser.cheek == null ||
          username == null) {
        state = ModelError(message: Intl.message('errorMsgReportUserInfo'));
        return -1;
      }

      final resp = await faceShapeRepository.requestFaceAnalysis(
        image: faceFromUser.originalImageFile!,
        username: username,
        cheekbone: faceFromUser.cheek!.toString(),
        jawShape: faceFromUser.chin!.name,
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
      final resp = await ref.read(faceShapeRepositoryProvider).getAnalysisPhoto(id);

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
