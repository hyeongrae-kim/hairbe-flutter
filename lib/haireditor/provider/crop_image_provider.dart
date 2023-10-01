import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cropImageProvider = StateProvider<Uint8List?> ((ref) => null);