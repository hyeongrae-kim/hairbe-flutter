// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hair_editor_images_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HairEditorImagesModel _$HairEditorImagesModelFromJson(
        Map<String, dynamic> json) =>
    HairEditorImagesModel(
      name: json['name'] as String,
      partPath: json['partPath'] as String,
      imgPath: json['imgPath'] as String,
      stickerCategory: json['stickerCategory'] as String,
    );

Map<String, dynamic> _$HairEditorImagesModelToJson(
        HairEditorImagesModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'partPath': instance.partPath,
      'imgPath': instance.imgPath,
      'stickerCategory': instance.stickerCategory,
    };
