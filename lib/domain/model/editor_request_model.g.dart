// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'editor_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditorRequestModel _$EditorRequestModelFromJson(Map<String, dynamic> json) =>
    EditorRequestModel(
      complete: json['complete'] as bool,
      freeGeneration: json['freeGeneration'] as bool,
      hasError: json['hasError'] as bool,
      imageName: json['imageName'] as String,
      imageWidth: json['imageWidth'] as int,
      imageHeight: json['imageHeight'] as int,
      originalImageUrl: json['originalImageUrl'] as String,
      startTime: json['startTime'] as String,
      editorRequestResultList:
          (json['editorRequestResultList'] as List<dynamic>)
              .map((e) =>
                  EditorRequestResultModel.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$EditorRequestModelToJson(EditorRequestModel instance) =>
    <String, dynamic>{
      'complete': instance.complete,
      'freeGeneration': instance.freeGeneration,
      'hasError': instance.hasError,
      'imageName': instance.imageName,
      'imageWidth': instance.imageWidth,
      'imageHeight': instance.imageHeight,
      'originalImageUrl': instance.originalImageUrl,
      'startTime': instance.startTime,
      'editorRequestResultList': instance.editorRequestResultList,
    };
