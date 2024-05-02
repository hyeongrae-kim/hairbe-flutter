import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/domain/model/editor_request_image_create_model.dart';
import 'package:hairbe_front/presentation/editor/editor_state.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';

import '../../datasource/repository/editor_repository_impl.dart';
import '../../domain/repository/editor_repository.dart';
import 'editor_result_provider.dart';

final editorStateProvider = NotifierProvider<EditorStateNotifier, EditorState>(EditorStateNotifier.new);

class EditorStateNotifier extends Notifier<EditorState> {
  @override
  EditorState build() {
    return EditorState(
      gender: Gender.women,
      originImageName: '',
      freeGeneration: false,
      selectedThumbnailName: [],
      selectedThumbnailUrl: [],
      imageSize: const Size(0, 0),
    );
  }

  String? getOriginalImagePath() {
    if (state.originImageName != '') {
      return ref.read(editorRepositoryProvider).getOriginalImagePath(state.originImageName);
    } else {
      return null;
    }
  }

  void setGender(Gender gender) {
    state = state.copyWith(gender: gender);
  }

  void setFreeGeneration(bool free) {
    state = state.copyWith(freeGeneration: free);
  }

  void setImageSize(Size imageSize){
    state = state.copyWith(imageSize: imageSize);
  }

  Future<void> setOriginImage(Uint8List originImgRawData) async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final String imgName = await editorRepository.saveOriginalImageToLocal(originImgRawData);
    state = state.copyWith(originImageName: imgName);
  }

  void setSelectedThumbnail({
    required List<String> thumbnailNames,
    required List<String> thumbnailUrls,
  }) {
    state = state.copyWith(
      selectedThumbnailName: thumbnailNames,
      selectedThumbnailUrl: thumbnailUrls,
    );
  }

  void setInit() {
    state = state.copyWith(
      gender: Gender.women,
      originImageName: '',
      freeGeneration: false,
      selectedThumbnailName: [],
      selectedThumbnailUrl: [],
    );
  }

  Future<void> requestGenerateImage() async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);
    String? userUuid = userRepositoryImpl.getLocalUserUuid();
    String? token = userRepositoryImpl.getLocalUserToken();
    String imgPath = editorRepository.getOriginalImagePath(state.originImageName);
    if (userUuid == null || token == null) {
      throw Exception("user info error");
    }
    try {
      final String uploadImageUrl = await editorRepository.getOriginalImageUploadUrl(state.gender.genderEn, state.originImageName);
      await editorRepository.uploadImageToRemoteStorage(File(imgPath), uploadImageUrl);
      /// Todo: Mq 사용할 때 순서 바뀐 주석된 버전 사용하기
      // await editorRepository.requestCreateWomanHairImage(EditorRequestImageCreateModel.createModelFromState(userUuid, token, state));
      // ref.read(editorResultProvider.notifier).fetchDataWhenRequestImage(state.originImageName);

      ref.read(editorResultProvider.notifier).fetchDataWhenRequestImage(state.originImageName, state.imageSize);
      editorRepository.requestCreateWomanHairImage(EditorRequestImageCreateModel.createModelFromState(userUuid, token, state));
    } catch (e) {
      throw Exception("server error");
    }
  }
}
