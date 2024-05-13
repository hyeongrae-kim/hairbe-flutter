import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';

part 'editor_request_model.g.dart';

@JsonSerializable()
class EditorRequestModel{
  final bool complete;
  final bool freeGeneration;
  final bool hasError;
  final String imageName;
  final int imageWidth;
  final int imageHeight;
  final String originalImageUrl;
  final String startTime;
  final List<EditorRequestResultModel> editorRequestResultList;

  EditorRequestModel({
    required this.complete,
    required this.freeGeneration,
    required this.hasError,
    required this.imageName,
    required this.imageWidth,
    required this.imageHeight,
    required this.originalImageUrl,
    required this.startTime,
    required this.editorRequestResultList,
});

  factory EditorRequestModel.fromJson(Map<String, dynamic> json)
  => _$EditorRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$EditorRequestModelToJson(this);
}
