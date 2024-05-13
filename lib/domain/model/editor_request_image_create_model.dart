import 'package:hairbe_front/presentation/editor/service/editor_state.dart';
import 'package:json_annotation/json_annotation.dart';

part 'editor_request_image_create_model.g.dart';

@JsonSerializable()
class EditorRequestImageCreateModel {
  final String imgName;
  final String userName;
  final String token;
  final List<String> thumbnailNameList;
  final bool freeGeneration;
  final int imageWidth;
  final int imageHeight;

  EditorRequestImageCreateModel({
    required this.imgName,
    required this.userName,
    required this.token,
    required this.thumbnailNameList,
    required this.freeGeneration,
    required this.imageWidth,
    required this.imageHeight,
  });

  factory EditorRequestImageCreateModel.fromJson(Map<String, dynamic> json)
  => _$EditorRequestImageCreateModelFromJson(json);

  Map<String, dynamic> toJson() => _$EditorRequestImageCreateModelToJson(this);

  static EditorRequestImageCreateModel createModelFromState(String userUuid, String token, EditorState editorState) {
    return EditorRequestImageCreateModel(
      imgName: editorState.originImageName,
      userName: userUuid,
      token: token,
      thumbnailNameList: editorState.selectedThumbnailName,
      freeGeneration: editorState.freeGeneration,
      imageWidth: editorState.imageSize.width.toInt(),
      imageHeight: editorState.imageSize.height.toInt(),
    );
  }
}
