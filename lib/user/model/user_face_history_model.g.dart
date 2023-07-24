// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_face_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserFaceHistoryModel _$UserFaceHistoryModelFromJson(
        Map<String, dynamic> json) =>
    UserFaceHistoryModel(
      id: json['id'] as int,
      title: json['title'] as String,
      imgUrl: json['imgUrl'] as String?,
    );

Map<String, dynamic> _$UserFaceHistoryModelToJson(
        UserFaceHistoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imgUrl': instance.imgUrl,
    };
