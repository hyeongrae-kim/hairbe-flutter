import 'package:json_annotation/json_annotation.dart';

part 'user_fcm_update_model.g.dart';

@JsonSerializable()
class UserFCMUpdateModel {
  final String username;
  final String newToken;
  final String beforeToken;

  const UserFCMUpdateModel({
    required this.username,
    required this.newToken,
    required this.beforeToken,
  });

  factory UserFCMUpdateModel.fromJson(Map<String, dynamic> json)
  => _$UserFCMUpdateModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserFCMUpdateModelToJson(this);
}
