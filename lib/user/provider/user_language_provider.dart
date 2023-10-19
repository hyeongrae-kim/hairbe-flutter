import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';

final userLanguageProvider = StateProvider<String>((ref) => KOREAN);