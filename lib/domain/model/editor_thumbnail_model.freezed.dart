// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_thumbnail_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EditorThumbnailModel _$EditorThumbnailModelFromJson(Map<String, dynamic> json) {
  return _EditorThumbnailModel.fromJson(json);
}

/// @nodoc
mixin _$EditorThumbnailModel {
  HairType get hairType => throw _privateConstructorUsedError;
  String get hairStyleName => throw _privateConstructorUsedError;
  String get thumbnailUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $EditorThumbnailModelCopyWith<EditorThumbnailModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditorThumbnailModelCopyWith<$Res> {
  factory $EditorThumbnailModelCopyWith(EditorThumbnailModel value,
          $Res Function(EditorThumbnailModel) then) =
      _$EditorThumbnailModelCopyWithImpl<$Res, EditorThumbnailModel>;
  @useResult
  $Res call({HairType hairType, String hairStyleName, String thumbnailUrl});
}

/// @nodoc
class _$EditorThumbnailModelCopyWithImpl<$Res,
        $Val extends EditorThumbnailModel>
    implements $EditorThumbnailModelCopyWith<$Res> {
  _$EditorThumbnailModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? hairType = null,
    Object? hairStyleName = null,
    Object? thumbnailUrl = null,
  }) {
    return _then(_value.copyWith(
      hairType: null == hairType
          ? _value.hairType
          : hairType // ignore: cast_nullable_to_non_nullable
              as HairType,
      hairStyleName: null == hairStyleName
          ? _value.hairStyleName
          : hairStyleName // ignore: cast_nullable_to_non_nullable
              as String,
      thumbnailUrl: null == thumbnailUrl
          ? _value.thumbnailUrl
          : thumbnailUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EditorThumbnailModelImplCopyWith<$Res>
    implements $EditorThumbnailModelCopyWith<$Res> {
  factory _$$EditorThumbnailModelImplCopyWith(_$EditorThumbnailModelImpl value,
          $Res Function(_$EditorThumbnailModelImpl) then) =
      __$$EditorThumbnailModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({HairType hairType, String hairStyleName, String thumbnailUrl});
}

/// @nodoc
class __$$EditorThumbnailModelImplCopyWithImpl<$Res>
    extends _$EditorThumbnailModelCopyWithImpl<$Res, _$EditorThumbnailModelImpl>
    implements _$$EditorThumbnailModelImplCopyWith<$Res> {
  __$$EditorThumbnailModelImplCopyWithImpl(_$EditorThumbnailModelImpl _value,
      $Res Function(_$EditorThumbnailModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? hairType = null,
    Object? hairStyleName = null,
    Object? thumbnailUrl = null,
  }) {
    return _then(_$EditorThumbnailModelImpl(
      hairType: null == hairType
          ? _value.hairType
          : hairType // ignore: cast_nullable_to_non_nullable
              as HairType,
      hairStyleName: null == hairStyleName
          ? _value.hairStyleName
          : hairStyleName // ignore: cast_nullable_to_non_nullable
              as String,
      thumbnailUrl: null == thumbnailUrl
          ? _value.thumbnailUrl
          : thumbnailUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EditorThumbnailModelImpl implements _EditorThumbnailModel {
  _$EditorThumbnailModelImpl(
      {required this.hairType,
      required this.hairStyleName,
      required this.thumbnailUrl});

  factory _$EditorThumbnailModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$EditorThumbnailModelImplFromJson(json);

  @override
  final HairType hairType;
  @override
  final String hairStyleName;
  @override
  final String thumbnailUrl;

  @override
  String toString() {
    return 'EditorThumbnailModel(hairType: $hairType, hairStyleName: $hairStyleName, thumbnailUrl: $thumbnailUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditorThumbnailModelImpl &&
            (identical(other.hairType, hairType) ||
                other.hairType == hairType) &&
            (identical(other.hairStyleName, hairStyleName) ||
                other.hairStyleName == hairStyleName) &&
            (identical(other.thumbnailUrl, thumbnailUrl) ||
                other.thumbnailUrl == thumbnailUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, hairType, hairStyleName, thumbnailUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EditorThumbnailModelImplCopyWith<_$EditorThumbnailModelImpl>
      get copyWith =>
          __$$EditorThumbnailModelImplCopyWithImpl<_$EditorThumbnailModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EditorThumbnailModelImplToJson(
      this,
    );
  }
}

abstract class _EditorThumbnailModel implements EditorThumbnailModel {
  factory _EditorThumbnailModel(
      {required final HairType hairType,
      required final String hairStyleName,
      required final String thumbnailUrl}) = _$EditorThumbnailModelImpl;

  factory _EditorThumbnailModel.fromJson(Map<String, dynamic> json) =
      _$EditorThumbnailModelImpl.fromJson;

  @override
  HairType get hairType;
  @override
  String get hairStyleName;
  @override
  String get thumbnailUrl;
  @override
  @JsonKey(ignore: true)
  _$$EditorThumbnailModelImplCopyWith<_$EditorThumbnailModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
