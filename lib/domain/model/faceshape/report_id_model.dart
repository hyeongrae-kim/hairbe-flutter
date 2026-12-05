import 'package:json_annotation/json_annotation.dart';

part 'report_id_model.g.dart';

@JsonSerializable()
class ReportIdModel {
  final int id;

  ReportIdModel({
    required this.id,
  });

  factory ReportIdModel.fromJson(Map<String, dynamic> json)
  => _$ReportIdModelFromJson(json);
}
