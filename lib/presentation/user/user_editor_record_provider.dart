import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/user/user_editor_record_state.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';

final userEditorRecordProvider = AsyncNotifierProvider<UserEditorRecordNotifier, UserEditorRecordState>(UserEditorRecordNotifier.new);

class UserEditorRecordNotifier extends AsyncNotifier<UserEditorRecordState> {
  Future<List<EditorRequestModel>> _fetchRemoteData() async {
    EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);
    String? userName = userRepositoryImpl.getLocalUserUuid();
    if (userName == null) {
      return [];
    }
    return await editorRepository.getEditorRequestList(userName);
  }

  @override
  Future<UserEditorRecordState> build() async {
    List<EditorRequestModel> editorRequests = await _fetchRemoteData();
    return UserEditorRecordState(
      editorRequests: editorRequests,
      editorImgCardLoadings: List.generate(editorRequests.length, (index) => true),
    );
  }

  Future<void> reloadData() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      List<EditorRequestModel> editorRequests = await _fetchRemoteData();
      return UserEditorRecordState(
        editorRequests: editorRequests,
        editorImgCardLoadings: List.generate(editorRequests.length, (index) => true),
      );
    });
  }

  String getOriginalImagePath(String imageName) {
    EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    return editorRepository.getOriginalImagePath(imageName);
  }

  // void setLoading(int index) {
  //   state.whenData((value) {
  //     List<bool> newLoadings = List<bool>.from(value.editorImgCardLoadings);
  //     newLoadings[index] = false;
  //     state = AsyncData(UserEditorRecordState(
  //       editorRequests: value.editorRequests,
  //       editorImgCardLoadings: newLoadings,
  //     ));
  //   });
  // }
}
