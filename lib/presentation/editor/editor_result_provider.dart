import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';

import 'editor_result_state.dart';

final editorResultProvider = NotifierProvider<EditorResultNotifier, EditorResultState>(EditorResultNotifier.new);

class EditorResultNotifier extends Notifier<EditorResultState> {
  @override
  EditorResultState build() {
    return EditorResultState(
      resultImages: [],
      originImgPath: '',
      freeGeneration: true,
      hasResult: false,
      imgRatio: 0,
    );
  }

  Future<void> requestGeneratingFreeImg({
    required Uint8List originImgRawData,
  }) async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String imgName = await editorRepository.saveOriginalImageToLocal(originImgRawData);
    final String originImgPath = editorRepository.getOriginalImagePath(imgName);
    final Size imageSize = CameraAndPhotoUtils.getFileImageSize(originImgPath);

    state = state.copyWith(
      originImgPath: originImgPath,
      freeGeneration: true,
      hasResult: false,
      imgRatio: imageSize.width/imageSize.height,
    );
  }

  Future<void> requestGeneratingPaidImg() async {

  }

  void getFreeGeneratedImg() {}
  void getPaidGeneratedImg() {}
}
