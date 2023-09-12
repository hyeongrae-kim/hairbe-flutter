
import 'package:json_annotation/json_annotation.dart';

part 'hair_editor_request_model.g.dart';

@JsonSerializable()
class HairEditorRequestModel {
  final String imgName;
  final String userName;
  final String token;

  const HairEditorRequestModel({
    required this.imgName,
    required this.userName,
    required this.token,
  });

  factory HairEditorRequestModel.fromJson(Map<String, dynamic> json)
  => _$HairEditorRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$HairEditorRequestModelToJson(this);
}
