import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:image/image.dart' as img;
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:uuid/uuid.dart';

final editorLocalDataSourceProvider = Provider((ref) {
  Directory tempDirectory = ref.watch(tempDirProvider).requireValue;
  return EditorLocalDataSource._(tempDirectory);
});

class EditorLocalDataSource {
  final Directory _tempDirectory;

  EditorLocalDataSource._(this._tempDirectory);

  Future<String> saveOriginalImage(Uint8List rawData) async {
    try{
      final String now = DateTime.now().year.toString() + DateTime.now().month.toString() + DateTime.now().day.toString();
      final String id = const Uuid().v4();
      final String imageName = '${id}_$now';

      final String directoryPath = '${_tempDirectory.path}/originImage';
      if(!Directory(directoryPath).existsSync()){
        await Directory(directoryPath).create();
      }

      final String imagePath = '$directoryPath/$imageName.png';
      await File(imagePath).create();
      await File(imagePath).writeAsBytes(rawData, flush: true);

      return imageName;
    } catch(e){
      throw Exception("Exception when save file to local directory");
    }
  }
  
  Future<void> saveResultImage(Uint8List rawData, String imageName) async {
    try {
      final String directoryPath = '${_tempDirectory.path}/resultImage';
      if(!Directory(directoryPath).existsSync()){
        await Directory(directoryPath).create();
      }
      final String imagePath = '$directoryPath/$imageName.png';
      await File(imagePath).create();
      await File(imagePath).writeAsBytes(rawData, flush: true);  
    } catch(e){
      throw Exception("Exception when save file to local directory");
    }
  }

  String getOriginalImagePath(String imageName) => '${_tempDirectory.path}/originImage/$imageName.png';
  String getResultImagePath(String imageName) => '${_tempDirectory.path}/resultImage/$imageName.png';

  /// ML Kit으로 사진 속 얼굴 수를 센다.
  Future<int> countFaces(File image) async {
    final options = FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
    );
    final faceDetector = FaceDetector(options: options);
    List<Face> faces = await faceDetector.processImage(
      InputImage.fromFile(image),
    );
    faceDetector.close();
    return faces.length;
  }

  /// 업로드용으로 사진을 압축한다. 긴 변이 1024px보다 크면 1024px로 줄인다.
  /// 사진을 읽지 못하면 null을 반환한다.
  Future<({Uint8List bytes, Size size})?> compressImage(File image, Size imageSize) async {
    final Uint8List originImgRawData = image.readAsBytesSync();
    Uint8List compressImgRawData = originImgRawData;
    const int compressSize = 1024;
    double imgWidth = imageSize.width;
    double imgHeight = imageSize.height;
    if (imgWidth > imgHeight) {
      if (imgWidth > compressSize) {
        compressImgRawData = await FlutterImageCompress.compressWithList(
          originImgRawData,
          minWidth: compressSize,
          minHeight: ((compressSize / imgWidth) * imgHeight).toInt(),
          format: CompressFormat.jpeg,
        );
        imgHeight = ((compressSize / imgWidth) * imgHeight).toInt().toDouble();
        imgWidth = compressSize.toDouble();
      } else {
        img.Image? decoded = img.decodeImage(originImgRawData);
        if (decoded == null) return null;
        compressImgRawData = img.encodeJpg(decoded);
      }
    } else {
      if (imgHeight > compressSize) {
        compressImgRawData = await FlutterImageCompress.compressWithList(
          originImgRawData,
          minWidth: ((compressSize / imgHeight) * imgWidth).toInt(),
          minHeight: compressSize,
          format: CompressFormat.jpeg,
        );
        imgWidth = ((compressSize / imgHeight) * imgWidth).toInt().toDouble();
        imgHeight = compressSize.toDouble();
      } else {
        img.Image? decoded = img.decodeImage(originImgRawData);
        if (decoded == null) return null;
        compressImgRawData = img.encodeJpg(decoded);
      }
    }
    return (bytes: compressImgRawData, size: Size(imgWidth, imgHeight));
  }

  /// 기기 갤러리에 사진을 저장한다.
  Future<bool> saveImageToGallery(Uint8List rawData) async {
    final result = await ImageGallerySaver.saveImage(rawData, quality: 100);
    return result['isSuccess'] as bool;
  }
}