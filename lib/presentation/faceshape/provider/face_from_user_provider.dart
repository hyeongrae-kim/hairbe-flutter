import 'dart:io';

import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final faceFromUserProvider = NotifierProvider<FaceFromUserNotifier, FaceFromUser>(FaceFromUserNotifier.new);

/// 얼굴형 분석에 쓸 사진과 사용자가 고른 광대, 턱 모양
class FaceFromUserNotifier extends Notifier<FaceFromUser> {
  @override
  FaceFromUser build() => FaceFromUser();

  changeOriginalImageFile(File originalImageFile){
    state = state.copyWith(originalImageFile: originalImageFile);
  }

  changeCheekImageFile(File cheekImageFile){
    state = state.copyWith(cheekImageFile: cheekImageFile);
  }

  changeChinImageFile(File chinImageFile){
    state = state.copyWith(chinImageFile: chinImageFile);
  }

  changeCheek(bool cheek){
    state = state.copyWith(cheek: cheek);
  }

  changeChin(Chin chin){
    state = state.copyWith(chin: chin);
  }
}
