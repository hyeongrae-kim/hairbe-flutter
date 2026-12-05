import 'package:hairbe_front/domain/model/base_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'face_report_data_model.g.dart';

@JsonSerializable(
  includeIfNull: true,
)
class FaceReportDataModel extends ModelBase {
  final FaceShapeReportModel faceShapeReportDto;
  final FaceRatioReportModel faceRatioReportDto;
  final FaceEyesReportModel faceEyesReportDto;
  final FaceTempleReportModel faceTempleReportDto;
  final FacePhiltrumReportModel facePhiltrumReportDto;
  final RecommendedStyleModel recommendedStylesDto;
  final AvoidStyleModel stylesToAvoidDto;
  final int faceAnalysisId;

  FaceReportDataModel({
    required this.faceShapeReportDto,
    required this.faceRatioReportDto,
    required this.faceEyesReportDto,
    required this.faceTempleReportDto,
    required this.facePhiltrumReportDto,
    required this.recommendedStylesDto,
    required this.stylesToAvoidDto,
    required this.faceAnalysisId,
  });

  factory FaceReportDataModel.fromJson(Map<String, dynamic> json) => _$FaceReportDataModelFromJson(json);
}

@JsonSerializable()
class FaceShapeReportModel {
  final int? id;
  final String? faceShapeType;
  final String? faceLengthType;
  final String? imgUrl;
  final String? prefix;
  final String? name;
  final String? description;

  FaceShapeReportModel({
    required this.id,
    required this.faceShapeType,
    required this.faceLengthType,
    required this.imgUrl,
    required this.prefix,
    required this.name,
    required this.description,
  });

  factory FaceShapeReportModel.fromJson(Map<String, dynamic> json) => _$FaceShapeReportModelFromJson(json);
}

@JsonSerializable()
class FaceDetailReportModel {
  final int? id;
  final String? title;
  final String? imgUrl;
  final String? description;

  FaceDetailReportModel({
    required this.id,
    required this.title,
    required this.imgUrl,
    required this.description,
  });

  factory FaceDetailReportModel.fromJson(Map<String, dynamic> json) => _$FaceDetailReportModelFromJson(json);
}

@JsonSerializable()
class FaceRatioReportModel extends FaceDetailReportModel {
  final String? faceRatioType;

  FaceRatioReportModel({
    required super.id,
    required this.faceRatioType,
    required super.imgUrl,
    required super.title,
    required super.description,
  });

  factory FaceRatioReportModel.fromJson(Map<String, dynamic> json) => _$FaceRatioReportModelFromJson(json);
}

@JsonSerializable()
class FaceEyesReportModel extends FaceDetailReportModel {
  final String? faceEyesReportDto;

  FaceEyesReportModel({
    required super.id,
    required this.faceEyesReportDto,
    required super.imgUrl,
    required super.title,
    required super.description,
  });

  factory FaceEyesReportModel.fromJson(Map<String, dynamic> json) => _$FaceEyesReportModelFromJson(json);
}

@JsonSerializable()
class FaceTempleReportModel extends FaceDetailReportModel {
  final String? faceTempleType;

  FaceTempleReportModel({
    required super.id,
    required this.faceTempleType,
    required super.imgUrl,
    required super.title,
    required super.description,
  });

  factory FaceTempleReportModel.fromJson(Map<String, dynamic> json) => _$FaceTempleReportModelFromJson(json);
}

@JsonSerializable()
class FacePhiltrumReportModel extends FaceDetailReportModel {
  final String? facePhiltrumType;

  FacePhiltrumReportModel({
    required super.id,
    required this.facePhiltrumType,
    required super.imgUrl,
    required super.title,
    required super.description,
  });

  factory FacePhiltrumReportModel.fromJson(Map<String, dynamic> json) => _$FacePhiltrumReportModelFromJson(json);
}

@JsonSerializable()
class RecommendedStyleModel {
  final SelectedStyleModel length;
  final SelectedStyleModel bang;
  final SelectedStyleModel layered;
  final SelectedStyleModel perm;

  RecommendedStyleModel({
    required this.length,
    required this.bang,
    required this.layered,
    required this.perm,
  });

  factory RecommendedStyleModel.fromJson(Map<String, dynamic> json) => _$RecommendedStyleModelFromJson(json);
}

@JsonSerializable()
class AvoidStyleModel {
  final SelectedStyleModel worst;
  final SelectedStyleModel secondWorst;

  AvoidStyleModel({
    required this.worst,
    required this.secondWorst,
  });

  factory AvoidStyleModel.fromJson(Map<String, dynamic> json) => _$AvoidStyleModelFromJson(json);
}

@JsonSerializable()
class SelectedStyleModel {
  final String? styleName;
  final String? hairStyleCode;
  final String? effectedBy;
  final String? imgUrl;
  final SelectedStyleReasonModel selectedReason;

  SelectedStyleModel({
    required this.hairStyleCode,
    required this.styleName,
    required this.effectedBy,
    required this.imgUrl,
    required this.selectedReason,
  });

  factory SelectedStyleModel.fromJson(Map<String, dynamic> json) => _$SelectedStyleModelFromJson(json);
}

@JsonSerializable()
class SelectedStyleReasonModel {
  final String? writtenAbout;
  final SelectedStyleDetailReasonModel reason;
  final SelectedStyleDetailReasonModel? preferredStyling;
  final List<String?>? imgUrls;

  SelectedStyleReasonModel({
    required this.writtenAbout,
    required this.reason,
    this.preferredStyling,
    required this.imgUrls,
  });

  factory SelectedStyleReasonModel.fromJson(Map<String, dynamic> json) => _$SelectedStyleReasonModelFromJson(json);
}

@JsonSerializable(
  includeIfNull: true,
)
class SelectedStyleDetailReasonModel {
  final String? title;
  final List<String?>? summerys;
  final List<String?>? paragraphs;

  SelectedStyleDetailReasonModel({
    required this.title,
    required this.summerys,
    required this.paragraphs,
  });

  factory SelectedStyleDetailReasonModel.fromJson(Map<String, dynamic> json) =>
      _$SelectedStyleDetailReasonModelFromJson(json);
}
