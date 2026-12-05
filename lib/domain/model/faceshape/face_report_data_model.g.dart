// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_report_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaceReportDataModel _$FaceReportDataModelFromJson(Map<String, dynamic> json) =>
    FaceReportDataModel(
      faceShapeReportDto: FaceShapeReportModel.fromJson(
          json['faceShapeReportDto'] as Map<String, dynamic>),
      faceRatioReportDto: FaceRatioReportModel.fromJson(
          json['faceRatioReportDto'] as Map<String, dynamic>),
      faceEyesReportDto: FaceEyesReportModel.fromJson(
          json['faceEyesReportDto'] as Map<String, dynamic>),
      faceTempleReportDto: FaceTempleReportModel.fromJson(
          json['faceTempleReportDto'] as Map<String, dynamic>),
      facePhiltrumReportDto: FacePhiltrumReportModel.fromJson(
          json['facePhiltrumReportDto'] as Map<String, dynamic>),
      recommendedStylesDto: RecommendedStyleModel.fromJson(
          json['recommendedStylesDto'] as Map<String, dynamic>),
      stylesToAvoidDto: AvoidStyleModel.fromJson(
          json['stylesToAvoidDto'] as Map<String, dynamic>),
      faceAnalysisId: json['faceAnalysisId'] as int,
    );

Map<String, dynamic> _$FaceReportDataModelToJson(
        FaceReportDataModel instance) =>
    <String, dynamic>{
      'faceShapeReportDto': instance.faceShapeReportDto,
      'faceRatioReportDto': instance.faceRatioReportDto,
      'faceEyesReportDto': instance.faceEyesReportDto,
      'faceTempleReportDto': instance.faceTempleReportDto,
      'facePhiltrumReportDto': instance.facePhiltrumReportDto,
      'recommendedStylesDto': instance.recommendedStylesDto,
      'stylesToAvoidDto': instance.stylesToAvoidDto,
      'faceAnalysisId': instance.faceAnalysisId,
    };

FaceShapeReportModel _$FaceShapeReportModelFromJson(
        Map<String, dynamic> json) =>
    FaceShapeReportModel(
      id: json['id'] as int?,
      faceShapeType: json['faceShapeType'] as String?,
      faceLengthType: json['faceLengthType'] as String?,
      imgUrl: json['imgUrl'] as String?,
      prefix: json['prefix'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$FaceShapeReportModelToJson(
        FaceShapeReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'faceShapeType': instance.faceShapeType,
      'faceLengthType': instance.faceLengthType,
      'imgUrl': instance.imgUrl,
      'prefix': instance.prefix,
      'name': instance.name,
      'description': instance.description,
    };

FaceDetailReportModel _$FaceDetailReportModelFromJson(
        Map<String, dynamic> json) =>
    FaceDetailReportModel(
      id: json['id'] as int?,
      title: json['title'] as String?,
      imgUrl: json['imgUrl'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$FaceDetailReportModelToJson(
        FaceDetailReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imgUrl': instance.imgUrl,
      'description': instance.description,
    };

FaceRatioReportModel _$FaceRatioReportModelFromJson(
        Map<String, dynamic> json) =>
    FaceRatioReportModel(
      id: json['id'] as int?,
      faceRatioType: json['faceRatioType'] as String?,
      imgUrl: json['imgUrl'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$FaceRatioReportModelToJson(
        FaceRatioReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imgUrl': instance.imgUrl,
      'description': instance.description,
      'faceRatioType': instance.faceRatioType,
    };

FaceEyesReportModel _$FaceEyesReportModelFromJson(Map<String, dynamic> json) =>
    FaceEyesReportModel(
      id: json['id'] as int?,
      faceEyesReportDto: json['faceEyesReportDto'] as String?,
      imgUrl: json['imgUrl'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$FaceEyesReportModelToJson(
        FaceEyesReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imgUrl': instance.imgUrl,
      'description': instance.description,
      'faceEyesReportDto': instance.faceEyesReportDto,
    };

FaceTempleReportModel _$FaceTempleReportModelFromJson(
        Map<String, dynamic> json) =>
    FaceTempleReportModel(
      id: json['id'] as int?,
      faceTempleType: json['faceTempleType'] as String?,
      imgUrl: json['imgUrl'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$FaceTempleReportModelToJson(
        FaceTempleReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imgUrl': instance.imgUrl,
      'description': instance.description,
      'faceTempleType': instance.faceTempleType,
    };

FacePhiltrumReportModel _$FacePhiltrumReportModelFromJson(
        Map<String, dynamic> json) =>
    FacePhiltrumReportModel(
      id: json['id'] as int?,
      facePhiltrumType: json['facePhiltrumType'] as String?,
      imgUrl: json['imgUrl'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$FacePhiltrumReportModelToJson(
        FacePhiltrumReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imgUrl': instance.imgUrl,
      'description': instance.description,
      'facePhiltrumType': instance.facePhiltrumType,
    };

RecommendedStyleModel _$RecommendedStyleModelFromJson(
        Map<String, dynamic> json) =>
    RecommendedStyleModel(
      length:
          SelectedStyleModel.fromJson(json['length'] as Map<String, dynamic>),
      bang: SelectedStyleModel.fromJson(json['bang'] as Map<String, dynamic>),
      layered:
          SelectedStyleModel.fromJson(json['layered'] as Map<String, dynamic>),
      perm: SelectedStyleModel.fromJson(json['perm'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RecommendedStyleModelToJson(
        RecommendedStyleModel instance) =>
    <String, dynamic>{
      'length': instance.length,
      'bang': instance.bang,
      'layered': instance.layered,
      'perm': instance.perm,
    };

AvoidStyleModel _$AvoidStyleModelFromJson(Map<String, dynamic> json) =>
    AvoidStyleModel(
      worst: SelectedStyleModel.fromJson(json['worst'] as Map<String, dynamic>),
      secondWorst: SelectedStyleModel.fromJson(
          json['secondWorst'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AvoidStyleModelToJson(AvoidStyleModel instance) =>
    <String, dynamic>{
      'worst': instance.worst,
      'secondWorst': instance.secondWorst,
    };

SelectedStyleModel _$SelectedStyleModelFromJson(Map<String, dynamic> json) =>
    SelectedStyleModel(
      hairStyleCode: json['hairStyleCode'] as String?,
      styleName: json['styleName'] as String?,
      effectedBy: json['effectedBy'] as String?,
      imgUrl: json['imgUrl'] as String?,
      selectedReason: SelectedStyleReasonModel.fromJson(
          json['selectedReason'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SelectedStyleModelToJson(SelectedStyleModel instance) =>
    <String, dynamic>{
      'styleName': instance.styleName,
      'hairStyleCode': instance.hairStyleCode,
      'effectedBy': instance.effectedBy,
      'imgUrl': instance.imgUrl,
      'selectedReason': instance.selectedReason,
    };

SelectedStyleReasonModel _$SelectedStyleReasonModelFromJson(
        Map<String, dynamic> json) =>
    SelectedStyleReasonModel(
      writtenAbout: json['writtenAbout'] as String?,
      reason: SelectedStyleDetailReasonModel.fromJson(
          json['reason'] as Map<String, dynamic>),
      preferredStyling: json['preferredStyling'] == null
          ? null
          : SelectedStyleDetailReasonModel.fromJson(
              json['preferredStyling'] as Map<String, dynamic>),
      imgUrls: (json['imgUrls'] as List<dynamic>?)
          ?.map((e) => e as String?)
          .toList(),
    );

Map<String, dynamic> _$SelectedStyleReasonModelToJson(
        SelectedStyleReasonModel instance) =>
    <String, dynamic>{
      'writtenAbout': instance.writtenAbout,
      'reason': instance.reason,
      'preferredStyling': instance.preferredStyling,
      'imgUrls': instance.imgUrls,
    };

SelectedStyleDetailReasonModel _$SelectedStyleDetailReasonModelFromJson(
        Map<String, dynamic> json) =>
    SelectedStyleDetailReasonModel(
      title: json['title'] as String?,
      summerys: (json['summerys'] as List<dynamic>?)
          ?.map((e) => e as String?)
          .toList(),
      paragraphs: (json['paragraphs'] as List<dynamic>?)
          ?.map((e) => e as String?)
          .toList(),
    );

Map<String, dynamic> _$SelectedStyleDetailReasonModelToJson(
        SelectedStyleDetailReasonModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'summerys': instance.summerys,
      'paragraphs': instance.paragraphs,
    };
