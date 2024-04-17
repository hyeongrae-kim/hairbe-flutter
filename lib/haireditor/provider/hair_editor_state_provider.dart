import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/editor/gender.dart';

enum HairEditorState {
  init,
  loading,
  complete,
}

final hairEditorStateProvider = StateProvider<HairEditorState>((ref) => HairEditorState.init);
final hairEditorPartTypeProvider = StateProvider<String?>((ref) => null);
final hairEditorGenderProvider = StateProvider<Gender>((ref) => Gender.man);
