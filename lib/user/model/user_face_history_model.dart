import 'package:json_annotation/json_annotation.dart';

part 'user_face_history_model.g.dart';

@JsonSerializable()
class UserFaceHistoryModel {
  final int id;
  final String title;
  final String? imgUrl;

  UserFaceHistoryModel({
    required this.id,
    required this.title,
    required this.imgUrl,
  });

  factory UserFaceHistoryModel.fromJson(Map<String, dynamic> json) => _$UserFaceHistoryModelFromJson(json);
}
