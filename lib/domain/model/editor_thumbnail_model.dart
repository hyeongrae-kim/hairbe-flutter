import 'package:freezed_annotation/freezed_annotation.dart';

part 'editor_thumbnail_model.freezed.dart';

part 'editor_thumbnail_model.g.dart';

@freezed
class EditorThumbnailModel with _$EditorThumbnailModel {
  factory EditorThumbnailModel({
    required String thumbnailPath,
    required String thumbnailName,
    required String thumbnailDisplayName,
    required String? hairStyleBangsDisplayName,
    required String? hairStyleLengthDisplayName,
    required String? hairStyleColorDisplayName,
    required String? hairStyleCategoryDisplayName,
    required bool active,
    required List<String>? hairStyleSubCategoryDisplayName,

  }) = _EditorThumbnailModel;

  factory EditorThumbnailModel.fromJson(Map<String, dynamic> json) => _$EditorThumbnailModelFromJson(json);
}
