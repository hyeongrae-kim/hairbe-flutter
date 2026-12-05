import 'package:json_annotation/json_annotation.dart';

part 'analysis_photo_model.g.dart';

@JsonSerializable()
class AnalysisPhotoModel{
  final FaceRatioModel faceRatio;
  final FacePointModel facePoint;
  final String imgPath;

  AnalysisPhotoModel({
    required this.faceRatio,
    required this.facePoint,
    required this.imgPath,
  });

  factory AnalysisPhotoModel.fromJson(Map<String, dynamic> json) => _$AnalysisPhotoModelFromJson(json);
}

@JsonSerializable()
class FaceRatioModel {
  double upperFace;
  double midFace;
  double lowerFace;
  double templeRatio;
  double faceWidth;
  double faceHeight;
  double eyesRatio;
  double philtrumRatio;

  FaceRatioModel({
    required this.upperFace,
    required this.midFace,
    required this.lowerFace,
    required this.templeRatio,
    required this.faceWidth,
    required this.faceHeight,
    required this.eyesRatio,
    required this.philtrumRatio,
  });

  factory FaceRatioModel.fromJson(Map<String, dynamic> json)
  => _$FaceRatioModelFromJson(json);
}

@JsonSerializable()
class FacePointModel {
  int upper_y;
  int middle_y;
  int lower_y;
  int bottom_y;
  int lib_y;
  int face_left_x;
  int face_right_x;
  int eye_x;
  int eye_y;

  FacePointModel({
    required this.upper_y,
    required this.middle_y,
    required this.lower_y,
    required this.bottom_y,
    required this.lib_y,
    required this.face_left_x,
    required this.face_right_x,
    required this.eye_x,
    required this.eye_y,
  });

  factory FacePointModel.fromJson(Map<String, dynamic> json) => _$FacePointModelFromJson(json);
}
