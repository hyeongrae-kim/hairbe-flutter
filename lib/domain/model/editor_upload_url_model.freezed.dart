// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_upload_url_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EditorUploadUrlModel _$EditorUploadUrlModelFromJson(Map<String, dynamic> json) {
  return _EditorUploadUrlModel.fromJson(json);
}

/// @nodoc
mixin _$EditorUploadUrlModel {
  String get objectKey => throw _privateConstructorUsedError;
  String get presignedUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $EditorUploadUrlModelCopyWith<EditorUploadUrlModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditorUploadUrlModelCopyWith<$Res> {
  factory $EditorUploadUrlModelCopyWith(EditorUploadUrlModel value,
          $Res Function(EditorUploadUrlModel) then) =
      _$EditorUploadUrlModelCopyWithImpl<$Res, EditorUploadUrlModel>;
  @useResult
  $Res call({String objectKey, String presignedUrl});
}

/// @nodoc
class _$EditorUploadUrlModelCopyWithImpl<$Res,
        $Val extends EditorUploadUrlModel>
    implements $EditorUploadUrlModelCopyWith<$Res> {
  _$EditorUploadUrlModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? objectKey = null,
    Object? presignedUrl = null,
  }) {
    return _then(_value.copyWith(
      objectKey: null == objectKey
          ? _value.objectKey
          : objectKey // ignore: cast_nullable_to_non_nullable
              as String,
      presignedUrl: null == presignedUrl
          ? _value.presignedUrl
          : presignedUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EditorUploadUrlModelImplCopyWith<$Res>
    implements $EditorUploadUrlModelCopyWith<$Res> {
  factory _$$EditorUploadUrlModelImplCopyWith(_$EditorUploadUrlModelImpl value,
          $Res Function(_$EditorUploadUrlModelImpl) then) =
      __$$EditorUploadUrlModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String objectKey, String presignedUrl});
}

/// @nodoc
class __$$EditorUploadUrlModelImplCopyWithImpl<$Res>
    extends _$EditorUploadUrlModelCopyWithImpl<$Res, _$EditorUploadUrlModelImpl>
    implements _$$EditorUploadUrlModelImplCopyWith<$Res> {
  __$$EditorUploadUrlModelImplCopyWithImpl(_$EditorUploadUrlModelImpl _value,
      $Res Function(_$EditorUploadUrlModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? objectKey = null,
    Object? presignedUrl = null,
  }) {
    return _then(_$EditorUploadUrlModelImpl(
      objectKey: null == objectKey
          ? _value.objectKey
          : objectKey // ignore: cast_nullable_to_non_nullable
              as String,
      presignedUrl: null == presignedUrl
          ? _value.presignedUrl
          : presignedUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EditorUploadUrlModelImpl implements _EditorUploadUrlModel {
  _$EditorUploadUrlModelImpl(
      {required this.objectKey, required this.presignedUrl});

  factory _$EditorUploadUrlModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$EditorUploadUrlModelImplFromJson(json);

  @override
  final String objectKey;
  @override
  final String presignedUrl;

  @override
  String toString() {
    return 'EditorUploadUrlModel(objectKey: $objectKey, presignedUrl: $presignedUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditorUploadUrlModelImpl &&
            (identical(other.objectKey, objectKey) ||
                other.objectKey == objectKey) &&
            (identical(other.presignedUrl, presignedUrl) ||
                other.presignedUrl == presignedUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, objectKey, presignedUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EditorUploadUrlModelImplCopyWith<_$EditorUploadUrlModelImpl>
      get copyWith =>
          __$$EditorUploadUrlModelImplCopyWithImpl<_$EditorUploadUrlModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EditorUploadUrlModelImplToJson(
      this,
    );
  }
}

abstract class _EditorUploadUrlModel implements EditorUploadUrlModel {
  factory _EditorUploadUrlModel(
      {required final String objectKey,
      required final String presignedUrl}) = _$EditorUploadUrlModelImpl;

  factory _EditorUploadUrlModel.fromJson(Map<String, dynamic> json) =
      _$EditorUploadUrlModelImpl.fromJson;

  @override
  String get objectKey;
  @override
  String get presignedUrl;
  @override
  @JsonKey(ignore: true)
  _$$EditorUploadUrlModelImplCopyWith<_$EditorUploadUrlModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
