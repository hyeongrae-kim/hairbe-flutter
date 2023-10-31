import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appDirPathProvider = StateProvider<String?>((ref) => null);
final tempDirPathProvider = StateProvider<String?>((ref) => null);
final prefProvider = Provider((ref) => SharedPreferences.getInstance());