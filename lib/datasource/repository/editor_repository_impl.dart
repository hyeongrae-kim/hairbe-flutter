import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/datasource/datasource/editor_local_datasource.dart';
import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';

final editorRepositoryProvider = Provider<EditorRepository>((ref) {
  EditorLocalDataSource editorLocalDataSource = ref.watch(editorLocalDataSourceProvider);
  return EditorRepositoryImpl._(editorLocalDataSource);
});

class EditorRepositoryImpl implements EditorRepository {
  final EditorLocalDataSource _editorLocalDataSource;


  EditorRepositoryImpl._(this._editorLocalDataSource);

  @override
  String getOriginalImagePath(String imgName) => _editorLocalDataSource.getOriginalImagePath(imgName);

  @override
  Future<String> saveOriginalImageToLocal(Uint8List rawData) async => await _editorLocalDataSource.saveOriginalImage(rawData);

  @override
  Future<List<EditorThumbnailModel>> getHairStyleThumbnailList() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    return [];
  }

}