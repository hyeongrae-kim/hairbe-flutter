import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ImageEditModel {
  final String bangImagePath;
  final img.Image bangImageMemory;
  final img.Image userImageMemory;
  final double screenW;
  final int originUserImgWidth;
  final int originUserImgHeight;
  final double hairImgWidth;
  final double hairImgHeight;
  final double hairImgOriginWidth;
  final double hairImgOriginHeight;
  final double hairImgAngle;
  final Offset hairImgPosition;

  ImageEditModel({
    required this.bangImagePath,
    required this.bangImageMemory,
    required this.userImageMemory,
    required this.screenW,
    required this.originUserImgWidth,
    required this.originUserImgHeight,
    required this.hairImgWidth,
    required this.hairImgHeight,
    required this.hairImgOriginWidth,
    required this.hairImgOriginHeight,
    required this.hairImgAngle,
    required this.hairImgPosition,
  });
}
