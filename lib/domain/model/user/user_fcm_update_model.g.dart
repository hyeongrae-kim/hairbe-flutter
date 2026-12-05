// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_fcm_update_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserFCMUpdateModel _$UserFCMUpdateModelFromJson(Map<String, dynamic> json) =>
    UserFCMUpdateModel(
      username: json['username'] as String,
      newToken: json['newToken'] as String,
      beforeToken: json['beforeToken'] as String,
    );

Map<String, dynamic> _$UserFCMUpdateModelToJson(UserFCMUpdateModel instance) =>
    <String, dynamic>{
      'username': instance.username,
      'newToken': instance.newToken,
      'beforeToken': instance.beforeToken,
    };
