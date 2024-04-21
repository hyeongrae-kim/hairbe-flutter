import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/presentation/editor/editor_state.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';

final editorStateProvider = NotifierProvider<EditorStateNotifier, EditorState>(EditorStateNotifier.new);

class EditorStateNotifier extends Notifier<EditorState> {
  @override
  EditorState build() {
    return EditorState(
      gender: Gender.women,
      originImgPath: '',
      freeGeneration: false,
    );
  }

  void setGender(Gender gender){
    state = state.copyWith(gender: gender);
  }

  void setFreeGeneration(bool free){
    state = state.copyWith(freeGeneration: free);
  }

  void setOriginImgPath(String originImagePath){
    state = state.copyWith(originImgPath: originImagePath);
  }
}
