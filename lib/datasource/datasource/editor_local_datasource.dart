import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/storages/storages.dart';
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

      final String imagePath = '$directoryPath/$imageName.jpeg';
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

  String getOriginalImagePath(String imageName) => '${_tempDirectory.path}/originImage/$imageName.jpeg';
  String getResultImagePath(String imageName) => '${_tempDirectory.path}/resultImage/$imageName.png';
}