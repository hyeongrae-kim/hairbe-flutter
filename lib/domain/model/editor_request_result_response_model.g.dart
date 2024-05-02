// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'editor_request_result_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditorRequestResultResponseModel _$EditorRequestResultResponseModelFromJson(
        Map<String, dynamic> json) =>
    EditorRequestResultResponseModel(
      originImageUrl: json['originImageUrl'] as String,
      imageWidth: json['imageWidth'] as int,
      imageHeight: json['imageHeight'] as int,
      freeGeneration: json['freeGeneration'] as bool,
      editorRequestResultDtoList:
          (json['editorRequestResultDtoList'] as List<dynamic>)
              .map((e) =>
                  EditorRequestResultModel.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$EditorRequestResultResponseModelToJson(
        EditorRequestResultResponseModel instance) =>
    <String, dynamic>{
      'originImageUrl': instance.originImageUrl,
      'imageWidth': instance.imageWidth,
      'imageHeight': instance.imageHeight,
      'freeGeneration': instance.freeGeneration,
      'editorRequestResultDtoList': instance.editorRequestResultDtoList,
    };
