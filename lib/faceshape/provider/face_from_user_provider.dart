import 'dart:io';

import 'package:hairbe_front/faceshape/model/face_from_user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final faceFromUserProvider = StateNotifierProvider<FaceFromUserNotifier, FaceFromUser>(
        (ref) => FaceFromUserNotifier());

class FaceFromUserNotifier extends StateNotifier<FaceFromUser> {
  FaceFromUserNotifier() : super(FaceFromUser());

  changeOriginalImageFile(File originalImageFile){
    state = state.copyWith(originalImageFile: originalImageFile);
  }

  changeCheekImageFile(File cheekImageFile){
    state = state.copyWith(cheekImageFile: cheekImageFile);
  }

  changeChinImageFile(File chinImageFile){
    state = state.copyWith(chinImageFile: chinImageFile);
  }

  changeGender(Gender gender){
    state = state.copyWith(gender: gender);
  }

  changeCheek(bool cheek){
    state = state.copyWith(cheek: cheek);
  }

  changeChin(Chin chin){
    state = state.copyWith(chin: chin);
  }

  changeUserName(String userName){
    state = state.copyWith(userName: userName);
  }
}
