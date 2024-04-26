import 'package:freezed_annotation/freezed_annotation.dart';

part 'editor_upload_url_model.g.dart';
part 'editor_upload_url_model.freezed.dart';

@freezed
class EditorUploadUrlModel with _$EditorUploadUrlModel {
  factory EditorUploadUrlModel({
    required String objectKey,
    required String presignedUrl,
}) = _EditorUploadUrlModel;

  factory EditorUploadUrlModel.fromJson(Map<String, dynamic> json) => _$EditorUploadUrlModelFromJson(json);
}