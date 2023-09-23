import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;

Future<bool> downloadAndSaveImg({
  required String imgUrl,
  required String dirPath,
  required String imgPath,
  required bool isResult,
}) async {
  try {
    /// Download image from S3 URL
    HttpClient httpClient = HttpClient();
    HttpClientRequest request = await httpClient.getUrl(Uri.parse(imgUrl));
    HttpClientResponse response = await request.close();
    Uint8List bytes = await consolidateHttpClientResponseBytes(response);

    /// Save image to User Directory
    if (!Directory(dirPath).existsSync()) {
      await Directory(dirPath).create();
    }

    /// image 중복에러 방지
    imageCache.clear();
    if (File(imgPath).existsSync()) {
      await File(imgPath).delete();
    }
    if (isResult) {
      /// Image Watermark
      img.Image? resultImg = await img.decodePngFile(imgPath);
      if(resultImg==null) return false;

      final byteData = await rootBundle.load('asset/img/result_image_watermark.png');
      img.Image? watermarkMemory = img.decodeImage(byteData.buffer.asUint8List());
      if(watermarkMemory==null) return false;

      img.compositeImage(resultImg, watermarkMemory);
      final watermarkImgRawData = img.encodePng(resultImg);

      File file = await File(imgPath).create();
      await file.writeAsBytes(watermarkImgRawData, mode: FileMode.writeOnly);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('image_updated', true);
    } else{
      File file = await File(imgPath).create();
      await file.writeAsBytes(bytes, mode: FileMode.writeOnly);
    }
  } catch (e) {
    return false;
  }
  return true;
}
