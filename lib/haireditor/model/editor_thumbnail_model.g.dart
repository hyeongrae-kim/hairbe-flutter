// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'editor_thumbnail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EditorThumbnailModelImpl _$$EditorThumbnailModelImplFromJson(
        Map<String, dynamic> json) =>
    _$EditorThumbnailModelImpl(
      thumbnailPath: json['thumbnailPath'] as String,
      thumbnailName: json['thumbnailName'] as String,
      thumbnailDisplayName: json['thumbnailDisplayName'] as String,
      hairStyleBangsDisplayName: json['hairStyleBangsDisplayName'] as String?,
      hairStyleLengthDisplayName: json['hairStyleLengthDisplayName'] as String?,
      hairStyleColorDisplayName: json['hairStyleColorDisplayName'] as String?,
      hairStyleCategoryDisplayName:
          json['hairStyleCategoryDisplayName'] as String?,
      active: json['active'] as bool,
      hairStyleSubCategoryDisplayName:
          (json['hairStyleSubCategoryDisplayName'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(),
    );

Map<String, dynamic> _$$EditorThumbnailModelImplToJson(
        _$EditorThumbnailModelImpl instance) =>
    <String, dynamic>{
      'thumbnailPath': instance.thumbnailPath,
      'thumbnailName': instance.thumbnailName,
      'thumbnailDisplayName': instance.thumbnailDisplayName,
      'hairStyleBangsDisplayName': instance.hairStyleBangsDisplayName,
      'hairStyleLengthDisplayName': instance.hairStyleLengthDisplayName,
      'hairStyleColorDisplayName': instance.hairStyleColorDisplayName,
      'hairStyleCategoryDisplayName': instance.hairStyleCategoryDisplayName,
      'active': instance.active,
      'hairStyleSubCategoryDisplayName':
          instance.hairStyleSubCategoryDisplayName,
    };
