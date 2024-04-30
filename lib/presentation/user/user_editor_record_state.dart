import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';

part 'user_editor_record_state.freezed.dart';

@freezed
class UserEditorRecordState with _$UserEditorRecordState {
  factory UserEditorRecordState({
    required List<EditorRequestModel> editorRequests,
    required List<bool> editorImgCardLoadings,
  }) = _UserEditorRecordState;
}
