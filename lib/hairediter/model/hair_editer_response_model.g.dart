// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hair_editer_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HairEditerResponseModel _$HairEditerResponseModelFromJson(
        Map<String, dynamic> json) =>
    HairEditerResponseModel(
      resultImg:
          const CustomFileConverter().fromJson(json['resultImg'] as String),
    );

Map<String, dynamic> _$HairEditerResponseModelToJson(
        HairEditerResponseModel instance) =>
    <String, dynamic>{
      'resultImg': const CustomFileConverter().toJson(instance.resultImg),
    };
