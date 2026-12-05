// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_create_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCreateRequestModel _$ReportCreateRequestModelFromJson(
        Map<String, dynamic> json) =>
    ReportCreateRequestModel(
      username: json['username'] as String,
      analysisFaceId: json['analysisFaceId'] as int,
    );

Map<String, dynamic> _$ReportCreateRequestModelToJson(
        ReportCreateRequestModel instance) =>
    <String, dynamic>{
      'username': instance.username,
      'analysisFaceId': instance.analysisFaceId,
    };
