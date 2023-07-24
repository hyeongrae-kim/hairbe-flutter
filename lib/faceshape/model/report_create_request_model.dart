import 'package:json_annotation/json_annotation.dart';

part 'report_create_request_model.g.dart';

@JsonSerializable()
class ReportCreateRequestModel {
  final String username;
  final int analysisFaceId;

  ReportCreateRequestModel({
    required this.username,
    required this.analysisFaceId,
  });

  factory ReportCreateRequestModel.fromJson(Map<String, dynamic> json)
  => _$ReportCreateRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReportCreateRequestModelToJson(this);
}
