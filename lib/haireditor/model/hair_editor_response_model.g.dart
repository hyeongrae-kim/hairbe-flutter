// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hair_editor_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HairEditorResponseModel _$HairEditorResponseModelFromJson(
        Map<String, dynamic> json) =>
    HairEditorResponseModel(
      resultImg:
          const CustomFileConverter().fromJson(json['resultImg'] as String),
    );

Map<String, dynamic> _$HairEditorResponseModelToJson(
        HairEditorResponseModel instance) =>
    <String, dynamic>{
      'resultImg': const CustomFileConverter().toJson(instance.resultImg),
    };
