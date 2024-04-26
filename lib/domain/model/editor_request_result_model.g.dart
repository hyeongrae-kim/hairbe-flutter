// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'editor_request_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditorRequestResultModel _$EditorRequestResultModelFromJson(
        Map<String, dynamic> json) =>
    EditorRequestResultModel(
      displayName: json['displayName'] as String,
      colorDisplayName: json['colorDisplayName'] as String?,
      lengthDisplayName: json['lengthDisplayName'] as String?,
      bangsDisplayName: json['bangsDisplayName'] as String?,
      styleDisplayName: json['styleDisplayName'] as String?,
      imgUrl: json['imgUrl'] as String,
    );

Map<String, dynamic> _$EditorRequestResultModelToJson(
        EditorRequestResultModel instance) =>
    <String, dynamic>{
      'displayName': instance.displayName,
      'colorDisplayName': instance.colorDisplayName,
      'lengthDisplayName': instance.lengthDisplayName,
      'bangsDisplayName': instance.bangsDisplayName,
      'styleDisplayName': instance.styleDisplayName,
      'imgUrl': instance.imgUrl,
    };
