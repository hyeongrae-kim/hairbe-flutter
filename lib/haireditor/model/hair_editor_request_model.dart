import 'package:json_annotation/json_annotation.dart';

part 'hair_editor_request_model.g.dart';

@JsonSerializable()
class HairEditorRequestModel {
  final String imgName;
  final String userName;
  final String token;
  final String gender;

  const HairEditorRequestModel({
    required this.imgName,
    required this.userName,
    required this.token,
    required this.gender,
  });

  factory HairEditorRequestModel.fromJson(Map<String, dynamic> json)
  => _$HairEditorRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$HairEditorRequestModelToJson(this);
}
