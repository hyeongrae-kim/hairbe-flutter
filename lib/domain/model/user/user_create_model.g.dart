// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_create_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserCreateModel _$UserCreateModelFromJson(Map<String, dynamic> json) =>
    UserCreateModel(
      deviceInfoRequest: DeviceInfoRequestModel.fromJson(
          json['deviceInfoRequest'] as Map<String, dynamic>),
      privacyPolicyAgreementRequest:
          PrivacyPolicyAgreementRequestModel.fromJson(
              json['privacyPolicyAgreementRequest'] as Map<String, dynamic>),
      language: json['language'] as String,
      paymentId: json['paymentId'] as String,
    );

Map<String, dynamic> _$UserCreateModelToJson(UserCreateModel instance) =>
    <String, dynamic>{
      'deviceInfoRequest': instance.deviceInfoRequest,
      'privacyPolicyAgreementRequest': instance.privacyPolicyAgreementRequest,
      'language': instance.language,
      'paymentId': instance.paymentId,
    };

DeviceInfoRequestModel _$DeviceInfoRequestModelFromJson(
        Map<String, dynamic> json) =>
    DeviceInfoRequestModel(
      registrationToken: json['registrationToken'] as String,
    );

Map<String, dynamic> _$DeviceInfoRequestModelToJson(
        DeviceInfoRequestModel instance) =>
    <String, dynamic>{
      'registrationToken': instance.registrationToken,
    };

PrivacyPolicyAgreementRequestModel _$PrivacyPolicyAgreementRequestModelFromJson(
        Map<String, dynamic> json) =>
    PrivacyPolicyAgreementRequestModel(
      advertisementConsent: json['advertisementConsent'] as bool,
      privacyPolicyConsent: json['privacyPolicyConsent'] as bool,
    );

Map<String, dynamic> _$PrivacyPolicyAgreementRequestModelToJson(
        PrivacyPolicyAgreementRequestModel instance) =>
    <String, dynamic>{
      'advertisementConsent': instance.advertisementConsent,
      'privacyPolicyConsent': instance.privacyPolicyConsent,
    };
