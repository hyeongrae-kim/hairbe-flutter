import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';

class CameraAndPhotoUtils {
  static Future<bool> processAlbumPermission(int version) async {
    bool requestStorage = version < 13 && Platform.isAndroid;
    PermissionStatus status = requestStorage ? await Permission.storage.status : await Permission.photos.status;

    if (status.isDenied) {
      if (requestStorage) {
        await [Permission.storage].request();
      } else {
        await [Permission.photos].request();
      }
      bool isAccepted = requestStorage ? await Permission.storage.isGranted : await Permission.photos.isGranted;
      if (isAccepted) {
        return true;
      } else {
        return false;
      }
    } else if (status.isPermanentlyDenied) {
      return false;
    } else {
      return true;
    }
  }

  static Future<bool> processCameraPermission() async {
    PermissionStatus status = await Permission.camera.status;
    if (status.isDenied) {
      await Permission.camera.request();
      if (await Permission.camera.isGranted) {
        return true;
      } else {
        return false;
      }
    } else if (status.isPermanentlyDenied) {
      return false;
    } else {
      return true;
    }
  }

  static Size getFileImageSize(String imgPath) {
    File imageFile = File(imgPath);
    Uint8List rawData = imageFile.readAsBytesSync();

    img.Image? image = img.decodeImage(rawData);
    if (image != null) {
      return Size(image.width.toDouble(), image.height.toDouble());
    } else {
      throw Exception("Fail to calculate image size from image util");
    }
  }
}
