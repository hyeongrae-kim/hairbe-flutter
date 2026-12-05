import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';

part 'editor_result_state.freezed.dart';

@freezed
class EditorResultState with _$EditorResultState {
  factory EditorResultState({
    required List<EditorRequestResultModel> resultImages,
    required String imageName,
    required String originImgPath,
    required String originImgUrl,
    required bool freeGeneration,
    required List<String> freePreviewNames,
    required bool hasResult,
    required Size imgSize,
    required List<GlobalKey> globalKeys,
    required int selectedImageIndex,
    required bool fromRecord,
    required int waitRank,
  }) = _EditorResultState;
}
