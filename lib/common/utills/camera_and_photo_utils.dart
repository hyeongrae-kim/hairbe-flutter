import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
          // context.push(destination);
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
        // context.push(destination);
        onSuccess();
      }
    }
  }
}
