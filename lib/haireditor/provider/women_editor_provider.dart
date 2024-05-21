import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/repository/app_info_repository_impl.dart';
import 'package:hairbe_front/haireditor/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';

final womenEditorProvider = AsyncNotifierProvider<WomenEditorNotifier, List<EditorThumbnailModel>>(WomenEditorNotifier.new);

class WomenEditorNotifier extends AsyncNotifier<List<EditorThumbnailModel>> {
  @override
  Future<List<EditorThumbnailModel>> build() async {
    final HairEditorRepositoryImpl editorRepository = ref.read(hairEditorRepositoryImplProvider);
    final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);
    String language = appInfoRepositoryImpl.deviceLnCode.toUpperCase();
    final thumbnailImages = await editorRepository.getHairStyleThumbnailList('WOMAN', language);
    thumbnailImages.sort((a, b) => b.active.toString().compareTo(a.active.toString()));

    return thumbnailImages;
  }

  void setSelected(int index) {
    state.whenData((value) {

    });
  }

  Future<void> fetchData() async {
    state = const AsyncValue.loading();
    try {
      final HairEditorRepositoryImpl editorRepository = ref.read(hairEditorRepositoryImplProvider);
      final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);
      String language = appInfoRepositoryImpl.deviceLnCode.toUpperCase();
      final thumbnailImages = await editorRepository.getHairStyleThumbnailList('WOMAN', language);
      thumbnailImages.sort((a, b) => b.active.toString().compareTo(a.active.toString()));

      state = AsyncValue.data(thumbnailImages);
    } catch (e) {
      state = AsyncValue.error(Exception('Fail to fetch new Data'), StackTrace.current);
    }
  }
}
