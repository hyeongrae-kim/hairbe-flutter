import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state_provider.dart';
import 'package:hairbe_front/presentation/editor/controller/editor_style_pick_state.dart';

final editorStylePickProvider = AsyncNotifierProvider<EditorStylePickNotifier, EditorStylePickState>(EditorStylePickNotifier.new);

class EditorStylePickNotifier extends AsyncNotifier<EditorStylePickState> {

  @override
  Future<EditorStylePickState> build() async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final EditorState editorState = ref.read(editorStateProvider);

    /// TODO: language user 정보에서 불러오기
    final thumbnailImages = await editorRepository.getHairStyleThumbnailList(editorState.gender.genderEn, 'KO');
    thumbnailImages.sort((a, b) => b.active.toString().compareTo(a.active.toString()));

    final selected = thumbnailImages.where((thumbnail) => thumbnail.active).expand((thumbnail) => [true]).toList();

    return EditorStylePickState(
      thumbnailImages: thumbnailImages,
      selected: selected,
      countSelected: selected.length,
      maxSelect: true,
    );
  }

  void setSelected(int index) {
    state.whenData((value) {
      if(index >= value.selected.length){
        return;
      }
      int currentCount = value.countSelected;
      List<bool> newSelected = List<bool>.from(value.selected);
      bool isCurrentlySelected = newSelected[index];

      if (isCurrentlySelected) {
        currentCount--;
        newSelected[index] = false;
      } else {
        if (currentCount < value.thumbnailImages.length) {
          newSelected[index] = true;
          currentCount++;
        }
      }
      state = AsyncValue.data(value.copyWith(
        selected: newSelected,
        countSelected: currentCount,
        maxSelect: currentCount >= value.selected.length,
      ));
    });
  }

  void setSelectedStyle() {
    state.whenData((value) {
      List<String> selectedThumbnailNames =
          value.selected.asMap().entries.where((element) => element.value).map((e) => value.thumbnailImages[e.key].thumbnailName).toList();
      List<String> selectedThumbnailUrls =
          value.selected.asMap().entries.where((element) => element.value).map((e) => value.thumbnailImages[e.key].thumbnailPath).toList();
      ref.read(editorStateProvider.notifier).setSelectedThumbnail(
            thumbnailNames: selectedThumbnailNames,
            thumbnailUrls: selectedThumbnailUrls,
          );
    });
  }

  Future<void> fetchData() async {
    state = const AsyncValue.loading();
    try {
      final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
      final EditorState editorState = ref.read(editorStateProvider);
      final thumbnailImages = await editorRepository.getHairStyleThumbnailList(editorState.gender.genderEn, 'KO');
      thumbnailImages.sort((a, b) => b.active.toString().compareTo(a.active.toString()));

      final selected = thumbnailImages.where((thumbnail) => thumbnail.active).expand((thumbnail) => [true]).toList();

      state = AsyncValue.data(EditorStylePickState(
        thumbnailImages: thumbnailImages,
        selected: selected,
        countSelected: selected.length,
        maxSelect: true,
      ));
    } catch (e) {
      state = AsyncValue.error(Exception('Fail to fetch new Data'), StackTrace.current);
    }
  }
}
