import 'package:json_annotation/json_annotation.dart';

part 'hair_editor_images_model.g.dart';

@JsonSerializable()
class HairEditorImagesModel {
  final String name;
  final String partPath;
  final String imgPath;
  final String stickerCategory;

  const HairEditorImagesModel({
    required this.name,
    required this.partPath,
    required this.imgPath,
    required this.stickerCategory,
  });

  factory HairEditorImagesModel.fromJson(Map<String, dynamic> json)
  => _$HairEditorImagesModelFromJson(json);

  Map<String, dynamic> toJson() => _$HairEditorImagesModelToJson(this);
}
