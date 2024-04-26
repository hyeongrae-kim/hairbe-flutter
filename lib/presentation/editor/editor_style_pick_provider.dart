import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';
import 'package:hairbe_front/presentation/editor/editor_state.dart';
import 'package:hairbe_front/presentation/editor/editor_state_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_style_pick_state.dart';

final editorStylePickProvider = AsyncNotifierProvider<EditorStylePickNotifier, EditorStylePickState>(EditorStylePickNotifier.new);

class EditorStylePickNotifier extends AsyncNotifier<EditorStylePickState> {
  @override
  Future<EditorStylePickState> build() async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final EditorState editorState = ref.read(editorStateProvider);

    /// TODO: language user 정보에서 불러오기
    final thumbnailImages = await editorRepository.getHairStyleThumbnailList(editorState.gender.genderEn, 'KO');

    print(thumbnailImages.length);
    final selected = List.generate(thumbnailImages.length, (index) => true);
    return EditorStylePickState(
      thumbnailImages: thumbnailImages,
      selected: selected,
      countSelected: thumbnailImages.length,
      maxSelect: true,
    );
  }

  void setSelected(int index) {
    state.whenData((value) {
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
        maxSelect: currentCount >= value.thumbnailImages.length,
      ));
    });
  }

  void setSelectedStyle() {
    state.whenData((value) {
      List<String> selectedThumbnailNames =
          value.thumbnailImages.asMap().entries.where((entry) => value.selected[entry.key]).map((entry) => entry.value.thumbnailName).toList();
      List<String> selectedThumbnailUrls =
          value.thumbnailImages.asMap().entries.where((entry) => value.selected[entry.key]).map((entry) => entry.value.thumbnailPath).toList();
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

      final selected = List.generate(thumbnailImages.length, (index) => true);
      state = AsyncValue.data(EditorStylePickState(
        thumbnailImages: thumbnailImages,
        selected: selected,
        countSelected: thumbnailImages.length,
        maxSelect: true,
      ));
    } catch (e) {
      state = AsyncValue.error(Exception('Fail to fetch new Data'), StackTrace.current);
    }
  }
}
