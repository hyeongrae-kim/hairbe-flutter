import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/faceshape/model/face_from_user_model.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/datasource/face_analysis_remote_data_source.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final faceAnalysisProvider = StateNotifierProvider((ref) {
  final faceAnalysisService = ref.watch(faceAnalysisRemoteDataSourceProvider);
  final faceFromUser = ref.watch(faceFromUserProvider);
  final notifier = FaceAnalysisStateNotifier(
    faceAnalysisService: faceAnalysisService,
    faceFromUser: faceFromUser,
    ref: ref,
  );

  return notifier;
});

class FaceAnalysisStateNotifier extends StateNotifier<ModelBase> {
  final FaceAnalysisRemoteDataSource faceAnalysisService;
  final FaceFromUser? faceFromUser;
  final Ref ref;

  FaceAnalysisStateNotifier({
    required this.faceAnalysisService,
    required this.faceFromUser,
    required this.ref,
  }) : super(ModelLoading());

  Future<int>requestFaceAnalysisId() async {
    state = ModelLoading();
    int faceAnalysisId;
    try {
      SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
      await pref.reload();
      String? username = pref.getString(USER_NAME_KEY);

      if (faceFromUser == null ||
          faceFromUser!.chin == null ||
          faceFromUser!.originalImageFile == null ||
          faceFromUser!.cheek == null ||
          username == null) {
        state = ModelError(message: Intl.message('errorMsgReportUserInfo'));
        return -1;
      }

      final resp = await faceAnalysisService.requestPhotoId(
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
      final resp = await faceAnalysisService.getAnalysisPhoto(faceAnalysisId: id);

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
