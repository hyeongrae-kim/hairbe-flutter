import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hairbe_front/presentation/editor/provider/gender.dart';

part 'editor_state.freezed.dart';

@freezed
class EditorState with _$EditorState {
  factory EditorState({
    required bool freeGeneration,
    required Gender gender,
    required String originImageName,
    required Size imageSize,
    required List<String> selectedThumbnailName,
    required List<String> selectedThumbnailUrl,
  }) = _EditorState;
}
