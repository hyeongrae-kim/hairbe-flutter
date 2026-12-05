import 'package:json_annotation/json_annotation.dart';

part 'face_shape_report_history_model.g.dart';

@JsonSerializable()
class FaceShapeReportHistoryModel {
  final int id;
  final String title;
  final String? imgUrl;

  FaceShapeReportHistoryModel({
    required this.id,
    required this.title,
    required this.imgUrl,
  });

  factory FaceShapeReportHistoryModel.fromJson(Map<String, dynamic> json) => _$FaceShapeReportHistoryModelFromJson(json);
}
