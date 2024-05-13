import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';

final cameraAndPhotoUtilsProvider = Provider<CameraAndPhotoUtils>((ref) {
  final UserRepositoryImpl userRepositoryImpl = ref.watch(userRepositoryImplProvider);
  return CameraAndPhotoUtils(userRepositoryImpl);
});

class CameraAndPhotoUtils {
  final UserRepositoryImpl _userRepositoryImpl;

  CameraAndPhotoUtils(this._userRepositoryImpl);

  Future<bool> processAlbumPermission() async {
    int version = await _userRepositoryImpl.getUserOsVersion();
    bool requestStorage = version < 13 && Platform.isAndroid;

    PermissionStatus status = requestStorage ? await Permission.storage.status : await Permission.photos.status;
    if(status.isGranted){
      return true;
    } else if (status.isDenied) {
      if (requestStorage) {
        final PermissionStatus status = await Permission.storage.request();
        return status.isGranted;
      } else {
        final PermissionStatus status = await Permission.photos.request();
        return status.isGranted;
      }
    } else {
      return false;
    }
  }

   Future<bool> processCameraPermission() async {
    PermissionStatus status = await Permission.camera.status;
    if(status.isGranted){
      return true;
    } else if (status.isDenied) {
      final PermissionStatus status = await Permission.camera.request();
      return status.isGranted;
    } else {
      return false;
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
