import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HairEditorState {
  init,
  loading,
  complete,
}

final hairEditorStateProvider = StateProvider<HairEditorState>((ref) => HairEditorState.init);
final hairEditorPartTypeProvider = StateProvider<String?>((ref) => null);
