import 'package:hairbe_front/common/model/base_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_collect_model.g.dart';

@JsonSerializable()
class UserCollectModel extends ModelBase {
  final int id;
  final String username;

  UserCollectModel({
    required this.id,
    required this.username,
  });

  factory UserCollectModel.fromJson(Map<String, dynamic> json) => _$UserCollectModelFromJson(json);
}
