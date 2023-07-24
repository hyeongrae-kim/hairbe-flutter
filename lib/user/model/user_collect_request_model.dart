import 'package:json_annotation/json_annotation.dart';

part 'user_collect_request_model.g.dart';

@JsonSerializable()
class UserCollectRequestModel {
  final String phoneNumber;
  final String username;

  UserCollectRequestModel({
    required this.phoneNumber,
    required this.username,
  });

  factory UserCollectRequestModel.fromJson(Map<String, dynamic> json)
  => _$UserCollectRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserCollectRequestModelToJson(this);
}
