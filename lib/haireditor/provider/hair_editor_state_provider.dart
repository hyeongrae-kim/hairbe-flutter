import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HairEditorState {
  init,
  loading,
  complete,
  error,
}

enum Gender{
  man,
  woman,
}

final hairEditorStateProvider = StateProvider<HairEditorState>((ref) => HairEditorState.init);
final hairEditorPartTypeProvider = StateProvider<String?>((ref) => null);
final hairEditorGenderProvider = StateProvider<Gender>((ref) => Gender.man);
