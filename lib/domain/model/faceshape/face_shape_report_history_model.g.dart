// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_shape_report_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaceShapeReportHistoryModel _$FaceShapeReportHistoryModelFromJson(
        Map<String, dynamic> json) =>
    FaceShapeReportHistoryModel(
      id: json['id'] as int,
      title: json['title'] as String,
      imgUrl: json['imgUrl'] as String?,
    );

Map<String, dynamic> _$FaceShapeReportHistoryModelToJson(
        FaceShapeReportHistoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imgUrl': instance.imgUrl,
    };
