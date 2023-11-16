import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';

class ImageResize {
  static const MethodChannel _channel = MethodChannel('image_resize');

  static Future<Uint8List> resizeImage(Uint8List imageData, int width, int height) async {
    return await _channel.invokeMethod('resizeImage', {
      'imageData': imageData,
      'width': width,
      'height': height,
    });
  }
}
