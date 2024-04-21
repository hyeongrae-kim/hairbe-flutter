import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';
import 'package:hairbe_front/presentation/editor/editor_style_pick_state.dart';

final editorStylePickProvider = AsyncNotifierProvider<EditorStylePickNotifier, EditorStylePickState>(EditorStylePickNotifier.new);

class EditorStylePickNotifier extends AsyncNotifier<EditorStylePickState> {
  final int maxCountSelect= 5;

  @override
  Future<EditorStylePickState> build() async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final thumbnailImages = await editorRepository.getHairStyleThumbnailList();

    /// Todo: change test code to active code
    // final selected = List.generate(thumbnailImages.length, (index) => false);
    final selected = List.generate(8, (index) => false);
    return EditorStylePickState(
      thumbnailImages: thumbnailImages,
      selected: selected,
      countSelected: 0,
      maxSelect: false,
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
        if (currentCount < maxCountSelect) {
          newSelected[index] = true;
          currentCount++;
        }
      }
      state = AsyncValue.data(value.copyWith(
        selected: newSelected,
        countSelected: currentCount,
        maxSelect: currentCount>=maxCountSelect,
      ));
    });
  }

  void setSelectedStyle(){

  }

  Future<void> fetchData() async {
    state = const AsyncValue.loading();
    try{
      final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
      final thumbnailImages = await editorRepository.getHairStyleThumbnailList();

      /// Todo: change test code to active code
      // final selected = List.generate(thumbnailImages.length, (index) => false);
      final selected = List.generate(8, (index) => false);
      state = AsyncValue.data(EditorStylePickState(
        thumbnailImages: thumbnailImages,
        selected: selected,
        countSelected: 0,
        maxSelect: false,
      ));
    } catch(e){
      state = AsyncValue.error(Exception('Fail to fetch new Data'), StackTrace.current);
    }
  }
}
