import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HairEditorState {
  init,
  loading,
  complete,
}

enum HairEditorPartType {
  BANG,
}

final hairEditorStateProvider = StateProvider<HairEditorState>((ref) => HairEditorState.init);
final hairEditorPartTypeProvider = StateProvider<HairEditorPartType?>((ref) => null);
