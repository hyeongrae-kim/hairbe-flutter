import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/presentation/editor/state/editor_photo_save_state.dart';

final editorPhotoSaveStateProvider = AutoDisposeNotifierProvider<EditorPhotoSaveNotifier, EditorPhotoSaveState>(EditorPhotoSaveNotifier.new);

class EditorPhotoSaveNotifier extends AutoDisposeNotifier<EditorPhotoSaveState> {
  @override
  EditorPhotoSaveState build() {
    return EditorPhotoSaveState(
      progressValue: 0,
      message: '불러오는 중...',
      canPop: false,
    );
  }

  void updateState(double? progressValue, String? message, bool? canPop){
    state = state.copyWith(
      progressValue: progressValue ?? state.progressValue,
      message: message ?? state.message,
      canPop: canPop ?? state.canPop,
    );
  }
}
