import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hairbe_front/domain/model/hair_type.dart';
import '../../domain/model/editor_thumbnail_model.dart';
import 'gender.dart';

part 'editor_state.freezed.dart';

@freezed
class EditorState with _$EditorState {
  factory EditorState({
    required Gender gender,
    required String hairStyleName,
    required HairType hairType,
    required String originImgPath,
    required List<EditorThumbnailModel> editorThumbnailList,
    required bool freeGeneration,
  }) = _EditorState;
}
