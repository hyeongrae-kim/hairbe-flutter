import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appDirPathProvider = StateProvider<String?>((ref) => null);
final tempDirPathProvider = StateProvider<String?>((ref) => null);

final prefProvider = Provider((ref) => SharedPreferences.getInstance());
final tempDirProvider = Provider((ref) => getTemporaryDirectory());
final appDirProvider = Provider((ref) => getApplicationDocumentsDirectory());