import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appDirPathProvider = StateProvider<String?>((ref) => null);
final tempDirPathProvider = StateProvider<String?>((ref) => null);
final prefProvider = StateProvider<SharedPreferences?>((ref) => null);
// final prefsProvider = FutureProvider<SharedPreferences>((ref) => SharedPreferences.getInstance());