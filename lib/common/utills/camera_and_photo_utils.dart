import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../component/permission_dialog.dart';

class CameraAndPhotoUtils {
  static Future<void> processAlbumPermission({
    required BuildContext context,
    required int version,
    required bool inDialog,
    required Function onSuccess,
  }) async {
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
        if (context.mounted) {
          if(inDialog) context.pop();
          onSuccess();
        }
      } else {
        if (context.mounted) {
          if(inDialog) context.pop();
          showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
        }
      }
    } else if (status.isPermanentlyDenied) {
      if (context.mounted) {
        if(inDialog) context.pop();
        showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
      }
    } else {
      if (context.mounted) {
        if(inDialog) context.pop();
        onSuccess();
      }
    }
  }

  static Size getFileImageSize(String imgPath){
    File imageFile = File(imgPath);
    Uint8List rawData = imageFile.readAsBytesSync();

    img.Image? image = img.decodeImage(rawData);
    if(image!=null){
      return Size(image.width.toDouble(), image.height.toDouble());
    } else{
      throw Exception("Fail to calculate image size from image util");
    }
  }
}
