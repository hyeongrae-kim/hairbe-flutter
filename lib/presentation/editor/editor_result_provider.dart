import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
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

  Future<void> fetchDataWhenComplete(String imageName) async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String originImgPath = editorRepository.getOriginalImagePath(imageName);
    final Size imageSize = CameraAndPhotoUtils.getFileImageSize(originImgPath);
    final List<EditorRequestResultModel>? resultImages = await editorRepository.getEditorRequestResultImages(imageName);

    state = state.copyWith(
      resultImages: resultImages,
      originImgPath: originImgPath,
      freeGeneration: false,
      // Todo: free Generation값도 생성완료시 받기
      hasResult: true,
      imgRatio: imageSize.width / imageSize.height,
    );
  }

  void fetchDataWhenRequestImage(String imageName) {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String originImgPath = editorRepository.getOriginalImagePath(imageName);
    final Size imageSize = CameraAndPhotoUtils.getFileImageSize(originImgPath);
    state = state.copyWith(
      resultImages: [],
      originImgPath: originImgPath,
      freeGeneration: false,
      hasResult: false,
      imgRatio: imageSize.width / imageSize.height,
    );
  }
}
