import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/repository/user_repository.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';

final cameraAndPhotoUtilsProvider = Provider<CameraAndPhotoUtils>((ref) {
  final UserRepository userRepository = ref.watch(userRepositoryProvider);
  final tempDirectory = ref.watch(tempDirProvider).requireValue;
  return CameraAndPhotoUtils(userRepository, tempDirectory);
});

class CameraAndPhotoUtils {
  final UserRepository _userRepository;
  final Directory _tempDirectory;

  CameraAndPhotoUtils(this._userRepository, this._tempDirectory);

  Future<bool> processAlbumPermission() async {
    int version = await _userRepository.getUserOsVersion();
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

  Size getFileImageSize(File imageFile) {
    Uint8List rawData = imageFile.readAsBytesSync();
    img.Image? image = img.decodeImage(rawData);
    if (image != null) {
      return Size(image.width.toDouble(), image.height.toDouble());
    } else {
      throw Exception("Fail to calculate image size from image util");
    }
  }

  Future<File> assetToFile(String assetPath, String name, String type) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();
    String tempPath = _tempDirectory.path;
    File file = File('$tempPath/$name.$type');
    if(file.existsSync()) return file;
    await file.writeAsBytes(bytes);
    return file;
  }
}
