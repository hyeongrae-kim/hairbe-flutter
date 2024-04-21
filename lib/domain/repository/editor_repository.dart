import 'dart:typed_data';

import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';

abstract interface class EditorRepository {
  Future<String> saveOriginalImageToLocal(Uint8List rawData);

  String getOriginalImagePath(String imgName);

  Future<List<EditorThumbnailModel>> getHairStyleThumbnailList();
}
