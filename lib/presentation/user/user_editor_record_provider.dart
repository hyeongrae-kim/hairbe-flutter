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
      snackBarMessage: null,
    );
  }

  Future<void> reloadData() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      List<EditorRequestModel> editorRequests = await _fetchRemoteData();
      return UserEditorRecordState(
        editorRequests: editorRequests,
        snackBarMessage: null,
      );
    });
  }

  String getLocalOriginalImagePath(String imageName) {
    EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    return editorRepository.getOriginalImagePath(imageName);
  }

  Future<void> deleteRequestResult(String imageName) async {
    List<EditorRequestModel> previousResults = state.requireValue.editorRequests;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      EditorRepository editorRepository = ref.read(editorRepositoryProvider);
      final resp = await editorRepository.deleteEditorRequest(imageName);
      if (resp) {
        List<EditorRequestModel> editorRequests = await _fetchRemoteData();
        return UserEditorRecordState(
          editorRequests: editorRequests,
          snackBarMessage: '삭제되었습니다.',
        );
      } else {
        return UserEditorRecordState(
          editorRequests: previousResults,
          snackBarMessage: '삭제에 실패하였습니다.',
        );
      }
    });
  }
}
