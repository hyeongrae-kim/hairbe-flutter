import 'package:shared_preferences/shared_preferences.dart';

void editorPrefsClear() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.reload();
  String? imgName = prefs.getString('image_name');
  String? part = prefs.getString('part');
  int? waitRank = prefs.getInt('wait_rank');
  String? startTime = prefs.getString('start_time');
  bool? updated = prefs.getBool('image_updated');

  if(imgName!=null) prefs.remove('image_name');
  if(part!=null) prefs.remove('part');
  if(waitRank!=null) prefs.remove('wait_rank');
  if(startTime!=null) prefs.remove('start_time');
  if(updated!=null) prefs.remove('image_updated');
}