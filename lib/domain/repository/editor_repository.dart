import 'dart:typed_data';

abstract interface class EditorRepository {
  Future<String> saveOriginalImageToLocal(Uint8List rawData);

  String getOriginalImagePath(String imgName);
}
