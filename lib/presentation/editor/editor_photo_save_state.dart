import 'package:freezed_annotation/freezed_annotation.dart';

part 'editor_photo_save_state.freezed.dart';

@freezed
class EditorPhotoSaveState with _$EditorPhotoSaveState {
  factory EditorPhotoSaveState({
    required double progressValue,
    required String message,
    required bool canPop,
  }) = _EditorPhotoSaveState;
}
