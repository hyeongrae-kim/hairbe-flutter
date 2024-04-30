import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';

part 'editor_request_model.g.dart';

@JsonSerializable()
class EditorRequestModel{
  final bool complete;
  final bool freeGeneration;
  final String imageName;
  final String startTime;
  final List<EditorRequestResultModel> editorRequestResultList;

  EditorRequestModel({
    required this.complete,
    required this.freeGeneration,
    required this.imageName,
    required this.startTime,
    required this.editorRequestResultList,
});

  factory EditorRequestModel.fromJson(Map<String, dynamic> json)
  => _$EditorRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$EditorRequestModelToJson(this);
}
