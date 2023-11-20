import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';

List<String> baldStates = [
  BALD_STATE_ERROR,
  BALD_STATE_ERROR_FACE_RECOG,
  BALD_STATE_COMPLETE,
  BALD_STATE_LOADING,
  BALD_STATE_INIT,
];

final hairEditorBaldStateProvider = StateProvider<String>((ref) => BALD_STATE_INIT);
final hairEditorBaldRankProvider = StateProvider<int?>((ref) => null);
final hairEditorBaldViewProvider = StateProvider<bool>((ref) => false);
