import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'editor_request_result_response_model.g.dart';

@JsonSerializable()
class EditorRequestResultResponseModel {
  final String originImageUrl;
  final int imageWidth;
  final int imageHeight;
  final bool freeGeneration;
  final List<EditorRequestResultModel> editorRequestResultDtoList;

  EditorRequestResultResponseModel({
    required this.originImageUrl,
    required this.imageWidth,
    required this.imageHeight,
    required this.freeGeneration,
    required this.editorRequestResultDtoList,
  });

  factory EditorRequestResultResponseModel.fromJson(Map<String, dynamic> json)
  => _$EditorRequestResultResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$EditorRequestResultResponseModelToJson(this);
}
