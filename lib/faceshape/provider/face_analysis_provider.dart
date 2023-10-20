import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/faceshape/model/face_from_user_model.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/repository/face_analysis_repository.dart';
import 'package:intl/intl.dart';

final faceAnalysisProvider = StateNotifierProvider((ref) {
  final faceAnalysisRepository = ref.watch(faceAnalysisRepositoryProvider);
  final faceFromUser = ref.watch(faceFromUserProvider);
  final storage = ref.watch(secureStorageProvider);
  final notifier = FaceAnalysisStateNotifier(
    faceAnalysisRepository: faceAnalysisRepository,
    faceFromUser: faceFromUser,
    storage: storage,
  );

  return notifier;
});

class FaceAnalysisStateNotifier extends StateNotifier<ModelBase> {
  final FaceAnalysisRepository faceAnalysisRepository;
  final FaceFromUser? faceFromUser;
  final FlutterSecureStorage storage;

  FaceAnalysisStateNotifier({
    required this.faceAnalysisRepository,
    required this.faceFromUser,
    required this.storage,
  }) : super(ModelLoading());

  Future<int>requestFaceAnalysisId() async {
    state = ModelLoading();
    int faceAnalysisId;
    try {
      String? username = await storage.read(key: "name");

      if (faceFromUser == null ||
          faceFromUser!.chin == null ||
          faceFromUser!.originalImageFile == null ||
          faceFromUser!.cheek == null ||
          username == null) {
        state = ModelError(message: Intl.message('errorMsgReportUserInfo'));
        return -1;
      }

      final resp = await faceAnalysisRepository.requestPhotoId(
        username: username,
        cheekbone: faceFromUser!.cheek!.toString(),
        jawShape: faceFromUser!.chin!.name,
        file: faceFromUser!.originalImageFile!,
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
      final resp = await faceAnalysisRepository.getAnalysisPhoto(faceAnalysisId: id);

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
