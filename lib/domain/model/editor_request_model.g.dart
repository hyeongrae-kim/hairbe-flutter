// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'editor_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditorRequestModel _$EditorRequestModelFromJson(Map<String, dynamic> json) =>
    EditorRequestModel(
      complete: json['complete'] as bool,
      freeGeneration: json['freeGeneration'] as bool,
      imageName: json['imageName'] as String,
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
      'imageName': instance.imageName,
      'startTime': instance.startTime,
      'editorRequestResultList': instance.editorRequestResultList,
    };
