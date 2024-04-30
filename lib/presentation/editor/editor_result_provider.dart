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
      imgSize: const Size(0, 0),
      globalKeys: [],
      selectedImageIndex: 0,
    );
  }

  Future<void> fetchDataWhenComplete(String imageName) async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String originImgPath = editorRepository.getOriginalImagePath(imageName);
    final Size imageSize = CameraAndPhotoUtils.getFileImageSize(originImgPath);
    final List<EditorRequestResultModel>? resultImages = await editorRepository.getEditorRequestResultImages(imageName);
    final List<GlobalKey> globalKeys = resultImages == null ? [] : List.generate(resultImages.length, (index) => GlobalKey());

    state = state.copyWith(
      resultImages: resultImages,
      originImgPath: originImgPath,
      freeGeneration: false,
      // Todo: free Generation값도 생성완료시 받기
      hasResult: true,
      imgSize: imageSize,
      globalKeys: globalKeys,
      selectedImageIndex: 0,
    );
  }

  void fetchDataFromRecord({
    required List<EditorRequestResultModel> resultImages,
    required String imageName,
    required bool freeGeneration,
  }) {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String originImgPath = editorRepository.getOriginalImagePath(imageName);
    final Size imageSize = CameraAndPhotoUtils.getFileImageSize(originImgPath);
    final List<GlobalKey> globalKeys = List.generate(resultImages.length, (index) => GlobalKey());
    state = state.copyWith(
      resultImages: resultImages,
      originImgPath: originImgPath,
      freeGeneration: freeGeneration,
      hasResult: true,
      imgSize: imageSize,
      globalKeys: globalKeys,
      selectedImageIndex: 0,
    );
  }

  void setSelectedIndex(int index) {
    state = state.copyWith(selectedImageIndex: index);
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
      imgSize: imageSize,
      globalKeys: [],
      selectedImageIndex: 0,
    );
  }
}
