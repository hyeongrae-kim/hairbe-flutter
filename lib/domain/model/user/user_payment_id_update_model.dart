import 'package:json_annotation/json_annotation.dart';

part 'user_payment_id_update_model.g.dart';

@JsonSerializable()
class UserPaymentIdUpdateModel {
  final String paymentId;
  final String username;

  UserPaymentIdUpdateModel({
    required this.paymentId,
    required this.username,
  });

  factory UserPaymentIdUpdateModel.fromJson(Map<String, dynamic> json)
  => _$UserPaymentIdUpdateModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserPaymentIdUpdateModelToJson(this);
}
