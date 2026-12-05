import 'package:json_annotation/json_annotation.dart';

part 'base_model.g.dart';

abstract class ModelBase {}

class ModelError extends ModelBase {
  final String message;

  ModelError({
    required this.message,
  });
}

class ModelLoading extends ModelBase {}


@JsonSerializable(
  genericArgumentFactories: true,
)
class Model<T> extends ModelBase {
  bool success;
  T? data;
  ErrorState? error;

  Model({
    required this.success,
    this.data,
    this.error,
  });
  
  factory Model.fromJson(Map<String, dynamic> json, T Function(Object? json) fromJsonT)
  => _$ModelFromJson(json, fromJsonT);
}

@JsonSerializable()
class ErrorState {
  String? code;
  String? message;

  ErrorState({
    this.code,
    this.message,
  });

  factory ErrorState.fromJson(Map<String, dynamic> json)
  => _$ErrorStateFromJson(json);
}

// // reloading
// class ModelRefetching extends ModelBase {}
// class ModelFetchingMore extends ModelBase {}
