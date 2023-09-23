import 'package:shared_preferences/shared_preferences.dart';

void editorPrefsClear() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.remove('image_name');
  prefs.remove('wait_rank');
  prefs.remove('start_time');
  prefs.remove('part');
  prefs.remove('image_updated');
}