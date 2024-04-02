import 'package:hairbe_front/common/const/default_values.dart';
import 'package:shared_preferences/shared_preferences.dart';

void editorPrefsClear() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.reload();
  String? imgName = prefs.getString(EDITOR_IMAGE_NAME_KEY);
  String? part = prefs.getString(EDITOR_PART_KEY);
  bool? updated = prefs.getBool(EDITOR_UPDATE_KEY);
  String? completeTime = prefs.getString(EDITOR_ESTIMATED_COMPLETION_TIME);

  if(imgName!=null) prefs.remove(EDITOR_IMAGE_NAME_KEY);
  if(part!=null) prefs.remove(EDITOR_PART_KEY);
  if(updated!=null) prefs.remove(EDITOR_UPDATE_KEY);
  if(completeTime!=null) prefs.remove(EDITOR_ESTIMATED_COMPLETION_TIME);
}