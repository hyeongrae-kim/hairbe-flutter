
import 'package:json_annotation/json_annotation.dart';

part 'editor_request_result_model.g.dart';

@JsonSerializable()
class EditorRequestResultModel {
  final String displayName;
  final String? colorDisplayName;
  final String? lengthDisplayName;
  final String? bangsDisplayName;
  final String? styleDisplayName;
  final String imgUrl;

  EditorRequestResultModel({
    required this.displayName,
    required this.colorDisplayName,
    required this.lengthDisplayName,
    required this.bangsDisplayName,
    required this.styleDisplayName,
    required this.imgUrl,
  });

  factory EditorRequestResultModel.fromJson(Map<String, dynamic> json)
  => _$EditorRequestResultModelFromJson(json);

  Map<String, dynamic> toJson() => _$EditorRequestResultModelToJson(this);
}
