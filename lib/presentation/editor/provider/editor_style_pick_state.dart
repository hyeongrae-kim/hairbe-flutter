import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';

part 'editor_style_pick_state.freezed.dart';

@freezed
class EditorStylePickState with _$EditorStylePickState {
  factory EditorStylePickState({
    required List<EditorThumbnailModel> thumbnailImages,
    required List<bool> selected,
    required int countSelected,
    required bool maxSelect,
  }) = _EditorStylePickState;
}
