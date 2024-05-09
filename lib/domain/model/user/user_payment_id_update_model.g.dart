// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_payment_id_update_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPaymentIdUpdateModel _$UserPaymentIdUpdateModelFromJson(
        Map<String, dynamic> json) =>
    UserPaymentIdUpdateModel(
      paymentId: json['paymentId'] as String,
      username: json['username'] as String,
    );

Map<String, dynamic> _$UserPaymentIdUpdateModelToJson(
        UserPaymentIdUpdateModel instance) =>
    <String, dynamic>{
      'paymentId': instance.paymentId,
      'username': instance.username,
    };
