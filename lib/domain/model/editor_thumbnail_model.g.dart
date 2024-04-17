// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'editor_thumbnail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EditorThumbnailModelImpl _$$EditorThumbnailModelImplFromJson(
        Map<String, dynamic> json) =>
    _$EditorThumbnailModelImpl(
      hairType: $enumDecode(_$HairTypeEnumMap, json['hairType']),
      hairStyleName: json['hairStyleName'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
    );

Map<String, dynamic> _$$EditorThumbnailModelImplToJson(
        _$EditorThumbnailModelImpl instance) =>
    <String, dynamic>{
      'hairType': _$HairTypeEnumMap[instance.hairType]!,
      'hairStyleName': instance.hairStyleName,
      'thumbnailUrl': instance.thumbnailUrl,
    };

const _$HairTypeEnumMap = {
  HairType.bang: 'bang',
  HairType.layered: 'layered',
  HairType.perm: 'perm',
  HairType.length: 'length',
};
