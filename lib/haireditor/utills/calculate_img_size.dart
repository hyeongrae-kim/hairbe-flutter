import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<Size> getAssetImgSize(String assetPath) async {
  final ByteData data = await rootBundle.load(assetPath);
  final Completer<Size> completer = Completer();

  // Load the image using Image widget
  final Image image = Image.memory(Uint8List.view(data.buffer));

  // Add a listener to the image stream to get the image dimensions
  image.image.resolve(const ImageConfiguration()).addListener(ImageStreamListener((ImageInfo info, bool _) {
    completer.complete(Size(
      info.image.width.toDouble(),
      info.image.height.toDouble(),
    ));
  }));

  return completer.future;
}