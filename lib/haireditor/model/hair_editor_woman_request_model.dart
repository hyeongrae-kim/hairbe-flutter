import 'package:json_annotation/json_annotation.dart';

part 'hair_editor_woman_request_model.g.dart';

@JsonSerializable()
class HairEditorWomanRequestModel {
  final String imgName;
  final String userName;
  final String token;
  final String thumbnailName;

  HairEditorWomanRequestModel({
    required this.imgName,
    required this.userName,
    required this.token,
    required this.thumbnailName,
  });

  HairEditorWomanRequestModel copyWith({
    String? imgName,
    String? userName,
    String? token,
    String? thumbnailName,
  }) {
    return HairEditorWomanRequestModel(
      imgName: imgName ?? this.imgName,
      userName: userName ?? this.userName,
      token: token ?? this.token,
      thumbnailName: thumbnailName ?? this.thumbnailName,
    );
  }

  factory HairEditorWomanRequestModel.fromJson(Map<String, dynamic> json) => _$HairEditorWomanRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$HairEditorWomanRequestModelToJson(this);
}
