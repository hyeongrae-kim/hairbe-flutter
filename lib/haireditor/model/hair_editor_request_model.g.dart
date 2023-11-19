// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hair_editor_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HairEditorRequestModel _$HairEditorRequestModelFromJson(
        Map<String, dynamic> json) =>
    HairEditorRequestModel(
      imgName: json['imgName'] as String,
      userName: json['userName'] as String,
      token: json['token'] as String,
      gender: json['gender'] as String,
    );

Map<String, dynamic> _$HairEditorRequestModelToJson(
        HairEditorRequestModel instance) =>
    <String, dynamic>{
      'imgName': instance.imgName,
      'userName': instance.userName,
      'token': instance.token,
      'gender': instance.gender,
    };
