import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

final photoDetailScreenProvider = StateProvider<AssetEntity?>((ref) => null);
final selectPhotoStateProvider = StateProvider<int>((ref) => -1);