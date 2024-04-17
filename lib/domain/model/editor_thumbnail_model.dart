import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hairbe_front/domain/model/hair_type.dart';

part 'editor_thumbnail_model.freezed.dart';

part 'editor_thumbnail_model.g.dart';

@freezed
class EditorThumbnailModel with _$EditorThumbnailModel {
  factory EditorThumbnailModel({
    required HairType hairType,
    required String hairStyleName,
    required String thumbnailUrl,
  }) = _EditorThumbnailModel;

  factory EditorThumbnailModel.fromJson(Map<String, dynamic> json) => _$EditorThumbnailModelFromJson(json);
}
