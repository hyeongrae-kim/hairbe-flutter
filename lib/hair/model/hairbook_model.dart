import 'package:hairbe_front/common/model/base_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'hairbook_model.g.dart';

@JsonSerializable()
class HairBookModel extends ModelBase {
  final int id;
  final String imgUrl;

  HairBookModel({
    required this.id,
    required this.imgUrl,
  });

  factory HairBookModel.fromJson(Map<String, dynamic> json) => _$HairBookModelFromJson(json);
}

