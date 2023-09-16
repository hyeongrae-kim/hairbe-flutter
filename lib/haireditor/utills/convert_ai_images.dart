import 'dart:math';

import 'package:flutter/services.dart';
import 'package:hairbe_front/common/const/ai_img_values.dart';
import 'package:image/image.dart' as img;

Future<(Uint8List, Uint8List, Uint8List)> convertAiImages({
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
  required List<List<img.Point>> eyes,
}) async {
  // final stopwatch = Stopwatch()..start();
  Uint8List originalImgRawData;
  Uint8List cannyImgRawData;
  Uint8List maskImgRawData;

  /// 1. Generate originalImgRawData - 기본 유저 사진
  originalImgRawData = img.encodePng(userImageMemory);

  /// 2. Generate cannyImgRawData - 유저 사진 위에 앞머리 씌운 사진, margin_size = 12, storke_szie = 2 기준으로 생성
  /// calculate ratio
  double ratio = originUserImgWidth / screenW;

  // print('뱅 이미지 회전 시작 ${stopwatch.elapsed}');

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
    dstX: ((bangImgPosition.dx + tmpPosX / 2 + 14) * ratio).toInt(), // strokeSize/2+marginSize
    dstY: ((bangImgPosition.dy + tmpPosY / 2 + 14) * ratio).toInt(),
  );
  // print('뱅 이미지 회전 끝 ${stopwatch.elapsed}');

  cannyImgRawData = img.encodePng(userImageMemory);

  // print('앞머리 씌운 사진 생성 ${stopwatch.elapsed}');

  /// 3. Generate maskImgRawData - 검은 바탕에 앞머리를 흰색으로 덮은 사진 생성. margin_size = 12, storke_szie = 2 기준으로 생성
  double scale = 1.2;

  /// 검은색 바탕 이미지 생성
  img.Image diffusionImage = img.Image(
    width: originUserImgWidth,
    height: originUserImgHeight,
  );

  // print('검정색 바탕 사진 생성 ${stopwatch.elapsed}');

  /// bang image 1.2배로 늘려주기
  img.Image bangScaleImageMemory = img.copyResize(
    bangImageMemory,
    width: (bangImageMemory.width * scale).toInt(),
    height: (bangImageMemory.height * scale).toInt(),
  );

  /// 1.2배 늘린 이미지 rotate
  bangRotateImageMemory = img.copyRotate(bangScaleImageMemory, angle: degree);

  /// Rotate로 인해 재조정 필요 값들 조정
  tmpPosX = bangImgWidth - bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth);
  tmpPosY = bangImgHeight - bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight);
  // print('뱅 이미지 리사이징 ${stopwatch.elapsed}');

  /// 검정 바탕색 채운 후 뱅 이미지 합성
  double newWidth = (bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth) - 4) * ratio;
  double newHeight = (bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight) - 4) * ratio;
  // img.gaussianBlur(bangRotateImageMemory, radius: 30);
  img.fill(diffusionImage, color: img.ColorFloat32.rgb(0, 0, 0));
  img.compositeImage(
    diffusionImage,
    bangRotateImageMemory,
    dstW: (newWidth).toInt(), // strokeSize/2 *2
    dstH: (newHeight).toInt(),
    dstX: ((bangImgPosition.dx + (tmpPosX) / 2 + 14) * ratio).toInt(), // strokeSize/2+marginSize
    dstY: ((bangImgPosition.dy + (tmpPosY) / 2 + 14) * ratio).toInt(),
  );

  // ('검정, 뱅 이미지 합성 ${stopwatch.elapsed}');

  /// 앞머리 부분 흰색으로 칠하기
  for (var x = 0; x < diffusionImage.width; x++) {
    var by = 0;
    var ey = 0;
    for (var y = 0; y < diffusionImage.height; y++) {
      final pixel = diffusionImage.getPixel(x, y);
      if (diffusionImage.getColor(0, 0, 0) != pixel.clone()) {
        by == 0 ? by = y : ey = y;
      }
    }
    if (by != ey) {
      for (by; by <= ey; by++) {
        diffusionImage.setPixelRgb(x, by, 255, 255, 255);
      }
    }
  }

  /// 눈 점 찍기
  for (final eye in eyes) {
    // 빈 공간 생기는 에러로 직접 구현
    // img.fillPolygon(diffusionImage, color: img.ColorFloat32.rgb(255, 255, 255), vertices: eye);
    double maxX = 0;
    double minX = double.infinity;
    double maxY = 0;
    double minY = double.infinity;
    for (final e in eye) {
      minX = min((e.x).toDouble(), minX);
      maxX = max((e.x).toDouble(), maxX);
      minY = min((e.y).toDouble(), minY);
      maxY = max((e.y).toDouble(), maxY);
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

  // print('앞머리칠하기 ${stopwatch.elapsed}');
  maskImgRawData = img.encodePng(diffusionImage);

  return (originalImgRawData, cannyImgRawData, maskImgRawData);
}

bool isInsidePolygon(List<img.Point> points, int length, double x, double y) {
  int counter = 0;
  for (int i = 0; i < length; i++) {
    img.Point p1 = points[i % length];
    img.Point p2 = points[(i + 1) % length];

    if (y > min(p1.y, p2.y) && y <= max(p1.y, p2.y) && x <= max(p1.x, p2.x) && p1.y != p2.y) {
      var xInters = (y - p1.y) * (p2.x - p1.x) / (p2.y - p1.y) + p1.x;
      if (p1.x == p2.x || x <= xInters) {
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
