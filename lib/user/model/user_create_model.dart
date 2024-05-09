import 'package:json_annotation/json_annotation.dart';

part 'user_create_model.g.dart';

@JsonSerializable()
class UserCreateModel {
  final DeviceInfoRequestModel deviceInfoRequest;
  final PrivacyPolicyAgreementRequestModel privacyPolicyAgreementRequest;
  final String language;
  final String paymentId;

  UserCreateModel({
    required this.deviceInfoRequest,
    required this.privacyPolicyAgreementRequest,
    required this.language,
    required this.paymentId,
  });

  UserCreateModel copyWith({
    DeviceInfoRequestModel? deviceInfoRequest,
    PrivacyPolicyAgreementRequestModel? privacyPolicyAgreementRequest,
    String? language,
    String? paymentId,
  }) {
    return UserCreateModel(
      deviceInfoRequest: deviceInfoRequest ?? this.deviceInfoRequest,
      privacyPolicyAgreementRequest: privacyPolicyAgreementRequest ?? this.privacyPolicyAgreementRequest,
      language: language ?? this.language,
      paymentId: paymentId ?? this.paymentId,
    );
  }

  factory UserCreateModel.fromJson(Map<String, dynamic> json) =>
      _$UserCreateModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserCreateModelToJson(this);
}

@JsonSerializable()
class DeviceInfoRequestModel {
  final String registrationToken;

  DeviceInfoRequestModel({
    required this.registrationToken,
  });

  factory DeviceInfoRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceInfoRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceInfoRequestModelToJson(this);
}

@JsonSerializable()
class PrivacyPolicyAgreementRequestModel {
  final bool advertisementConsent;
  final bool privacyPolicyConsent;

  PrivacyPolicyAgreementRequestModel({
    required this.advertisementConsent,
    required this.privacyPolicyConsent,
  });

  factory PrivacyPolicyAgreementRequestModel.fromJson(
          Map<String, dynamic> json) =>
      _$PrivacyPolicyAgreementRequestModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PrivacyPolicyAgreementRequestModelToJson(this);
}
