// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_photo_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalysisPhotoModel _$AnalysisPhotoModelFromJson(Map<String, dynamic> json) =>
    AnalysisPhotoModel(
      faceRatio:
          FaceRatioModel.fromJson(json['faceRatio'] as Map<String, dynamic>),
      facePoint:
          FacePointModel.fromJson(json['facePoint'] as Map<String, dynamic>),
      imgPath: json['imgPath'] as String,
    );

Map<String, dynamic> _$AnalysisPhotoModelToJson(AnalysisPhotoModel instance) =>
    <String, dynamic>{
      'faceRatio': instance.faceRatio,
      'facePoint': instance.facePoint,
      'imgPath': instance.imgPath,
    };

FaceRatioModel _$FaceRatioModelFromJson(Map<String, dynamic> json) =>
    FaceRatioModel(
      upperFace: (json['upperFace'] as num).toDouble(),
      midFace: (json['midFace'] as num).toDouble(),
      lowerFace: (json['lowerFace'] as num).toDouble(),
      templeRatio: (json['templeRatio'] as num).toDouble(),
      faceWidth: (json['faceWidth'] as num).toDouble(),
      faceHeight: (json['faceHeight'] as num).toDouble(),
      eyesRatio: (json['eyesRatio'] as num).toDouble(),
      philtrumRatio: (json['philtrumRatio'] as num).toDouble(),
    );

Map<String, dynamic> _$FaceRatioModelToJson(FaceRatioModel instance) =>
    <String, dynamic>{
      'upperFace': instance.upperFace,
      'midFace': instance.midFace,
      'lowerFace': instance.lowerFace,
      'templeRatio': instance.templeRatio,
      'faceWidth': instance.faceWidth,
      'faceHeight': instance.faceHeight,
      'eyesRatio': instance.eyesRatio,
      'philtrumRatio': instance.philtrumRatio,
    };

FacePointModel _$FacePointModelFromJson(Map<String, dynamic> json) =>
    FacePointModel(
      upper_y: json['upper_y'] as int,
      middle_y: json['middle_y'] as int,
      lower_y: json['lower_y'] as int,
      bottom_y: json['bottom_y'] as int,
      lib_y: json['lib_y'] as int,
      face_left_x: json['face_left_x'] as int,
      face_right_x: json['face_right_x'] as int,
      eye_x: json['eye_x'] as int,
      eye_y: json['eye_y'] as int,
    );

Map<String, dynamic> _$FacePointModelToJson(FacePointModel instance) =>
    <String, dynamic>{
      'upper_y': instance.upper_y,
      'middle_y': instance.middle_y,
      'lower_y': instance.lower_y,
      'bottom_y': instance.bottom_y,
      'lib_y': instance.lib_y,
      'face_left_x': instance.face_left_x,
      'face_right_x': instance.face_right_x,
      'eye_x': instance.eye_x,
      'eye_y': instance.eye_y,
    };
