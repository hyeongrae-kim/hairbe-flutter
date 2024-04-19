import 'package:freezed_annotation/freezed_annotation.dart';

part 'editor_result_image_model.freezed.dart';

part 'editor_result_image_model.g.dart';

@freezed
class EditorResultImageModel with _$EditorResultImageModel {
  factory EditorResultImageModel({
    required String resultImgUrl,
    required String hairStyleName,
  }) = _EditorResultImageModel;

  factory EditorResultImageModel.fromJson(Map<String, dynamic> json) => _$EditorResultImageModelFromJson(json);
}
