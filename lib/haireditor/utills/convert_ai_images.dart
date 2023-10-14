import 'dart:math';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

// Future<void> convertCannyImage({
//   required img.Image bangRotateImageMemory,
//   required img.Image userImageMemory,
//   required double bangImgWidth,
//   required double bangImgHeight,
//   required double bangImgOriginWidth,
//   required double bangImgOriginHeight,
//   required double ratio,
//   required Offset bangImgPosition,
//   required double bangRotateImagePosX,
//   required double bangRotateImagePosY,
//   required String cannyImgPath,
// }) async {
//   img.compositeImage(
//     userImageMemory,
//     bangRotateImageMemory,
//     dstW: ((bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth) - 4) * ratio).toInt(), // strokeSize/2 *2
//     dstH: ((bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight) - 4) * ratio).toInt(),
//     dstX: ((bangImgPosition.dx + bangRotateImagePosX / 2 + 17) * ratio).toInt(), // strokeSize/2+marginSize
//     dstY: ((bangImgPosition.dy + bangRotateImagePosY / 2 + 17) * ratio).toInt(),
//   );
//
//   Uint8List cannyImgRawData = img.encodePng(userImageMemory);
//   await File(cannyImgPath).writeAsBytes(cannyImgRawData, flush: true);
// }
//
// Future<void> convertMaskImage({
//   required img.Image bangRotateImageMemory,
//   required double bangRotateImageWidth,
//   required double bangRotateImageHeight,
//   required Offset bangImgPosition,
//   required double bangRotateImagePosX,
//   required double bangRotateImagePosY,
//   required double ratio,
//   required int originUserImgWidth,
//   required int originUserImgHeight,
//   required String maskImgPath,
//
// }) async {
//   /// 검은색 바탕 이미지 생성
//   img.Image diffusionImage = img.Image(
//     width: originUserImgWidth,
//     height: originUserImgHeight,
//   );
//   img.fill(diffusionImage, color: img.ColorFloat32.rgb(0, 0, 0));
//   img.compositeImage(
//     diffusionImage,
//     bangRotateImageMemory,
//     dstW: (bangRotateImageWidth).toInt(), // strokeSize/2 *2
//     dstH: (bangRotateImageHeight).toInt(),
//     dstX: ((bangImgPosition.dx + (bangRotateImagePosX) / 2 + 17) * ratio).toInt(), // strokeSize/2+marginSize
//     dstY: ((bangImgPosition.dy + (bangRotateImagePosY) / 2 + 17) * ratio).toInt(),
//   );
// }

(Uint8List, Uint8List, Uint8List) convertAiImages({
  required img.Image bangImageMemory,
  required img.Image userImageMemory,
  required int originUserImgWidth,
  required int originUserImgHeight,
  required double screenW,
  required double bangImgAngle,
  required double bangImgWidth,
  required double bangImgHeight,
  required double bangImgOriginWidth,
  required double bangImgOriginHeight,
  required Offset bangImgPosition,
  required List<List<(int, int)>> eyes,
}) {
  Uint8List originalImgRawData;
  Uint8List cannyImgRawData;
  Uint8List maskImgRawData;

  // final stopwatch = Stopwatch()..start();

  /// 1. Generate originalImgRawData - 기본 유저 사진
  originalImgRawData = img.encodePng(userImageMemory);

  // print('기본이미지 제작 완료: ${stopwatch.elapsed}');

  /// 2. Generate cannyImgRawData - 유저 사진 위에 앞머리 씌운 사진, margin_size = 12, storke_szie = 2 기준으로 생성
  /// calculate ratio
  double ratio = originUserImgWidth / screenW;

  /// Bang Image Rotate
  double degree = bangImgAngle * (180 / pi);
  img.Image bangRotateImageMemory = img.copyRotate(bangImageMemory, angle: degree);

  /// image를 rotate를 하고 나면 width, height에 오차가 발생함. 이를 해결하기 위해 만듬.
  double tmpPosX = bangImgWidth - bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth);
  double tmpPosY = bangImgHeight - bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight);

  img.compositeImage(
    userImageMemory,
    bangRotateImageMemory,
    dstW: ((bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth) - 4) * ratio).toInt(), // strokeSize/2 *2
    dstH: ((bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight) - 4) * ratio).toInt(),
    dstX: ((bangImgPosition.dx + tmpPosX / 2 + 17) * ratio).toInt(), // strokeSize/2+marginSize
    dstY: ((bangImgPosition.dy + tmpPosY / 2 + 17) * ratio).toInt(),
  );

  cannyImgRawData = img.encodePng(userImageMemory);

  // print('마스크 이미지 제작 완료: ${stopwatch.elapsed}');

  /// 3. Generate maskImgRawData - 검은 바탕에 앞머리를 흰색으로 덮은 사진 생성. margin_size = 12, storke_szie = 2 기준으로 생성
  // double scale = 1.2;

  /// 검은색 바탕 이미지 생성
  img.Image diffusionImage = img.Image(
    width: originUserImgWidth,
    height: originUserImgHeight,
  );

  /// 가우시안 블러 시간 오래 걸리므로 이미지 사이즈 재조정 후 블러. 그리고 다시 재조정
  final int originBangWidth = bangRotateImageMemory.width;
  final int originBangHeight = bangRotateImageMemory.height;
  bangRotateImageMemory = img.copyResize(bangRotateImageMemory, width: originBangWidth~/5, height: originBangHeight~/5);
  img.gaussianBlur(bangRotateImageMemory, radius: 6);
  bangRotateImageMemory = img.copyResize(bangRotateImageMemory, width: originBangWidth, height: originBangHeight);

  /// 뱅 이미지 합성
  double newWidth = (bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth) - 4) * ratio;
  double newHeight = (bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight) - 4) * ratio;
  // img.gaussianBlur(bangRotateImageMemory, radius: 30);
  img.fill(diffusionImage, color: img.ColorFloat32.rgb(0, 0, 0));
  img.compositeImage(
    diffusionImage,
    bangRotateImageMemory,
    dstW: (newWidth).toInt(), // strokeSize/2 *2
    dstH: (newHeight).toInt(),
    dstX: ((bangImgPosition.dx + (tmpPosX) / 2 + 17) * ratio).toInt(), // strokeSize/2+marginSize
    dstY: ((bangImgPosition.dy + (tmpPosY) / 2 + 17) * ratio).toInt(),
  );

  // print('캐니 이미지 1: ${stopwatch.elapsed}');

  /// 앞머리 부분 흰색으로 칠하기
  for (var x = 0; x < diffusionImage.width; x++) {
    for (var y = 0; y < diffusionImage.height; y++) {
      final pixel = diffusionImage.getPixel(x, y);
      if (diffusionImage.getColor(0, 0, 0) != pixel.clone()) {
        diffusionImage.setPixelRgb(x, y, 255, 255, 255);
      }
    }
  }

  // print('캐니 이미지 2: ${stopwatch.elapsed}');

  /// 눈 점 찍기
  for (final eye in eyes) {
    double maxX = 0;
    double minX = double.infinity;
    double maxY = 0;
    double minY = double.infinity;
    for (final e in eye) {
      minX = min((e.$1).toDouble(), minX);
      maxX = max((e.$1).toDouble(), maxX);
      minY = min((e.$2).toDouble(), minY);
      maxY = max((e.$2).toDouble(), maxY);
    }
    int length = eye.length;
    for (double x = minX; x <= maxX; x++) {
      for (double y = minY; y <= maxY; y++) {
        if (isInsidePolygon(eye, length, x, y)) {
          img.drawPixel(diffusionImage, x.toInt(), y.toInt(), img.ColorFloat32.rgb(0, 0, 0));
        }
      }
    }
  }
  // print('캐니 이미지 3: ${stopwatch.elapsed}');

  // print('앞머리칠하기 ${stopwatch.elapsed}');
  maskImgRawData = img.encodePng(diffusionImage);

  return (originalImgRawData, cannyImgRawData, maskImgRawData);
}

bool isInsidePolygon(List<(int, int)> points, int length, double x, double y) {
  int counter = 0;
  for (int i = 0; i < length; i++) {
    final p1 = points[i % length];
    final p2 = points[(i + 1) % length];

    if (y > min(p1.$2, p2.$2) && y <= max(p1.$2, p2.$2) && x <= max(p1.$1, p2.$1) && p1.$2 != p2.$2) {
      var xInters = (y - p1.$2) * (p2.$1 - p1.$1) / (p2.$2 - p1.$2) + p1.$1;
      if (p1.$1 == p2.$1 || x <= xInters) {
        counter += 1;
      }
    }
  }

  if (counter == 1) {
    return true;
  } else {
    return false;
  }
}
