import 'package:json_annotation/json_annotation.dart';

part 'hair_editor_upload_url_model.g.dart';

@JsonSerializable()
class HairEditorUploadUrlModel {
  final String objectKey;
  final String presignedUrl;

  HairEditorUploadUrlModel({
    required this.objectKey,
    required this.presignedUrl,
  });

  factory HairEditorUploadUrlModel.fromJson(Map<String, dynamic> json)
  => _$HairEditorUploadUrlModelFromJson(json);
}
