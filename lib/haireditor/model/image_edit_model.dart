import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ImageEditModel {
  final Uint8List userImgCompressData;
  final String bangImgPath;
  final double imgViewSize;
  final int imgOriginWidth;
  final double hairImgAngle;
  final double hairImgWidth;
  final double hairImgHeight;
  final double hairImgOriginWidth;
  final double hairImgOriginHeight;
  final double hairImgPositionDx;
  final double hairImgPositionDy;
  final List<List<img.Point>> eyesList;

  ImageEditModel({
    required this.userImgCompressData,
    required this.bangImgPath,
    required this.imgViewSize,
    required this.imgOriginWidth,
    required this.hairImgAngle,
    required this.hairImgWidth,
    required this.hairImgHeight,
    required this.hairImgOriginWidth,
    required this.hairImgOriginHeight,
    required this.hairImgPositionDx,
    required this.hairImgPositionDy,
    required this.eyesList,
  });
}
