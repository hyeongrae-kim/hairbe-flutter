import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/domain/model/hair_type.dart';
import 'package:hairbe_front/presentation/editor/editor_state.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';

final editorViewModelProvider = NotifierProvider<EditorViewModelNotifier, EditorState>(EditorViewModelNotifier.new);

class EditorViewModelNotifier extends Notifier<EditorState> {
  @override
  EditorState build() {
    return EditorState(
      gender: Gender.women,
      hairStyleName: '',
      hairType: HairType.bang,
      originImgPath: '',
      editorThumbnailList: [],
      freeGeneration: false,
    );
  }
}
