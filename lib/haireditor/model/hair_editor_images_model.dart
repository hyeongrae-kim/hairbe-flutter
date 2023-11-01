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

  HairEditorImagesModel copyWith({
    String? name,
    String? partPath,
    String? imgPath,
    String? stickerCategory,
  }) {
    return HairEditorImagesModel(
      name: name ?? this.name,
      partPath: partPath ?? this.partPath,
      imgPath: imgPath ?? this.imgPath,
      stickerCategory: stickerCategory ?? this.stickerCategory,
    );
  }

  factory HairEditorImagesModel.fromJson(Map<String, dynamic> json) => _$HairEditorImagesModelFromJson(json);

  Map<String, dynamic> toJson() => _$HairEditorImagesModelToJson(this);
}
