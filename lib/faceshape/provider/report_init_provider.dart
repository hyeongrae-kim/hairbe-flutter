import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/faceshape/model/face_from_user_model.dart';

final initChin = StateProvider<Chin>((ref) => Chin.SQUARE);
final initCheek = StateProvider<bool>((ref) => false);