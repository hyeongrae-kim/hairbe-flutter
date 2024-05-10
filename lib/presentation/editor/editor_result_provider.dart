import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/domain/model/editor_request_result_response_model.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';
import 'package:hairbe_front/presentation/editor/editor_photo_save_provider.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

import 'editor_result_state.dart';

final editorResultProvider = NotifierProvider<EditorResultNotifier, EditorResultState>(EditorResultNotifier.new);

class EditorResultNotifier extends Notifier<EditorResultState> {
  @override
  EditorResultState build() {
    return EditorResultState(
      resultImages: [],
      imageName: '',
      originImgPath: '',
      originImgUrl: '',
      freeGeneration: true,
      freePreviewNames: [],
      hasResult: false,
      imgSize: const Size(0, 0),
      globalKeys: [],
      selectedImageIndex: 0,
      fromRecord: false,
      waitRank: 0,
    );
  }

  void fetchDataWhenRequestImage(String imageName, Size imageSize, int waitRank) {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String originImgPath = editorRepository.getOriginalImagePath(imageName);
    state = state.copyWith(
      resultImages: [],
      imageName: imageName,
      originImgPath: originImgPath,
      originImgUrl: '',
      freeGeneration: false,
      hasResult: false,
      imgSize: imageSize,
      globalKeys: [],
      selectedImageIndex: 0,
      fromRecord: false,
      waitRank: waitRank,
    );
  }

  Future<void> fetchDataWhenComplete(String imageName) async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final EditorRequestResultResponseModel resp = await editorRepository.getEditorRequestResultImages(imageName);
    final String originImgPath = editorRepository.getOriginalImagePath(imageName);

    final String originImgUrl = resp.originImageUrl;
    final Size imageSize = Size(resp.imageWidth.toDouble(), resp.imageHeight.toDouble());
    final bool freeGeneration = resp.freeGeneration;
    final List<String> freePreviewNames = freeGeneration ? editorRepository.getFreePreviewNames() : [];
    final List<EditorRequestResultModel> resultImages = resp.editorRequestResultDtoList;

    final List<GlobalKey> globalKeys = List.generate(resultImages.length, (index) => GlobalKey());

    state = state.copyWith(
      resultImages: resultImages,
      imageName: imageName,
      originImgPath: File(originImgPath).existsSync() ? originImgPath  : '',
      originImgUrl: originImgUrl,
      freeGeneration: freeGeneration,
      freePreviewNames: freePreviewNames,
      hasResult: true,
      imgSize: imageSize,
      globalKeys: globalKeys,
      selectedImageIndex: 0,
      fromRecord: false,
    );
  }

  void fetchDataFromRecord({
    required List<EditorRequestResultModel> resultImages,
    required String imageName,
    required bool freeGeneration,
    required Size imageSize,
    required String originImgUrl,
  }) {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String originImgPath = editorRepository.getOriginalImagePath(imageName);
    final List<GlobalKey> globalKeys = List.generate(resultImages.length, (index) => GlobalKey());

    final List<String> freePreviewNames = freeGeneration ? editorRepository.getFreePreviewNames() : [];

    state = state.copyWith(
      resultImages: resultImages,
      imageName: imageName,
      originImgPath: File(originImgPath).existsSync() ? originImgPath  : '' ,
      originImgUrl: originImgUrl,
      freeGeneration: freeGeneration,
      freePreviewNames: freePreviewNames,
      hasResult: true,
      imgSize: imageSize,
      globalKeys: globalKeys,
      selectedImageIndex: 0,
      fromRecord: true,
    );
  }

  void setSelectedIndex(int index) {
    state = state.copyWith(selectedImageIndex: index);
  }

  Future<bool> saveSingleImage() async {
    try{
      final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
      String imageUrl = state.resultImages[state.selectedImageIndex].imgUrl;
      Uint8List rawData = await editorRepository.downloadImageFromUrl(imageUrl);
      final result = await ImageGallerySaver.saveImage(rawData, quality: 100);
      if(!result['isSuccess']){
        return false;
      }
      return true;
    } catch(e){
      return false;
    }
  }

  Future<void> saveAllImage() async {
    int maxCount = 0;
    int currentCount = 0;
    try{
      final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
      final List<String> urls = state.resultImages.map((e) => e.imgUrl).toList();
      maxCount = urls.length;

      for (final url in urls) {
        Uint8List rawData = await editorRepository.downloadImageFromUrl(url);
        final result = await ImageGallerySaver.saveImage(rawData, quality: 100);
        if(!result['isSuccess']){
          ref.read(editorPhotoSaveStateProvider.notifier).updateState(null, '에러가 발생했습니다. ($currentCount / $maxCount)', true);
          return;
        } else{
          currentCount += 1;
          ref.read(editorPhotoSaveStateProvider.notifier).updateState(currentCount/maxCount, '$currentCount / $maxCount', false);
        }
      }
    } catch(e){
      ref.read(editorPhotoSaveStateProvider.notifier).updateState(null, '에러가 발생했습니다. ($currentCount / $maxCount)', true);
    }
    ref.read(editorPhotoSaveStateProvider.notifier).updateState(1, '성공!', true);
  }

}
