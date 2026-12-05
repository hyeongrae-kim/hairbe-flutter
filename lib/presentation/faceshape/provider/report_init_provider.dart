import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_state.dart';

final initChinProvider = StateProvider<Chin>((ref) => Chin.SQUARE);
final initCheekProvider = StateProvider<bool>((ref) => false);