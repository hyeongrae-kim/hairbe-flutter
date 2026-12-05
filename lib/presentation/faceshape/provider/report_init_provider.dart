import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_state.dart';

final initChin = StateProvider<Chin>((ref) => Chin.SQUARE);
final initCheek = StateProvider<bool>((ref) => false);