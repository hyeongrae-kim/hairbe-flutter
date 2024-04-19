// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_result_image_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EditorResultImageModel _$EditorResultImageModelFromJson(
    Map<String, dynamic> json) {
  return _EditorResultImageModel.fromJson(json);
}

/// @nodoc
mixin _$EditorResultImageModel {
  String get resultImgUrl => throw _privateConstructorUsedError;
  String get hairStyleName => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $EditorResultImageModelCopyWith<EditorResultImageModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditorResultImageModelCopyWith<$Res> {
  factory $EditorResultImageModelCopyWith(EditorResultImageModel value,
          $Res Function(EditorResultImageModel) then) =
      _$EditorResultImageModelCopyWithImpl<$Res, EditorResultImageModel>;
  @useResult
  $Res call({String resultImgUrl, String hairStyleName});
}

/// @nodoc
class _$EditorResultImageModelCopyWithImpl<$Res,
        $Val extends EditorResultImageModel>
    implements $EditorResultImageModelCopyWith<$Res> {
  _$EditorResultImageModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resultImgUrl = null,
    Object? hairStyleName = null,
  }) {
    return _then(_value.copyWith(
      resultImgUrl: null == resultImgUrl
          ? _value.resultImgUrl
          : resultImgUrl // ignore: cast_nullable_to_non_nullable
              as String,
      hairStyleName: null == hairStyleName
          ? _value.hairStyleName
          : hairStyleName // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EditorResultImageModelImplCopyWith<$Res>
    implements $EditorResultImageModelCopyWith<$Res> {
  factory _$$EditorResultImageModelImplCopyWith(
          _$EditorResultImageModelImpl value,
          $Res Function(_$EditorResultImageModelImpl) then) =
      __$$EditorResultImageModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String resultImgUrl, String hairStyleName});
}

/// @nodoc
class __$$EditorResultImageModelImplCopyWithImpl<$Res>
    extends _$EditorResultImageModelCopyWithImpl<$Res,
        _$EditorResultImageModelImpl>
    implements _$$EditorResultImageModelImplCopyWith<$Res> {
  __$$EditorResultImageModelImplCopyWithImpl(
      _$EditorResultImageModelImpl _value,
      $Res Function(_$EditorResultImageModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resultImgUrl = null,
    Object? hairStyleName = null,
  }) {
    return _then(_$EditorResultImageModelImpl(
      resultImgUrl: null == resultImgUrl
          ? _value.resultImgUrl
          : resultImgUrl // ignore: cast_nullable_to_non_nullable
              as String,
      hairStyleName: null == hairStyleName
          ? _value.hairStyleName
          : hairStyleName // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EditorResultImageModelImpl implements _EditorResultImageModel {
  _$EditorResultImageModelImpl(
      {required this.resultImgUrl, required this.hairStyleName});

  factory _$EditorResultImageModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$EditorResultImageModelImplFromJson(json);

  @override
  final String resultImgUrl;
  @override
  final String hairStyleName;

  @override
  String toString() {
    return 'EditorResultImageModel(resultImgUrl: $resultImgUrl, hairStyleName: $hairStyleName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditorResultImageModelImpl &&
            (identical(other.resultImgUrl, resultImgUrl) ||
                other.resultImgUrl == resultImgUrl) &&
            (identical(other.hairStyleName, hairStyleName) ||
                other.hairStyleName == hairStyleName));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, resultImgUrl, hairStyleName);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EditorResultImageModelImplCopyWith<_$EditorResultImageModelImpl>
      get copyWith => __$$EditorResultImageModelImplCopyWithImpl<
          _$EditorResultImageModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EditorResultImageModelImplToJson(
      this,
    );
  }
}

abstract class _EditorResultImageModel implements EditorResultImageModel {
  factory _EditorResultImageModel(
      {required final String resultImgUrl,
      required final String hairStyleName}) = _$EditorResultImageModelImpl;

  factory _EditorResultImageModel.fromJson(Map<String, dynamic> json) =
      _$EditorResultImageModelImpl.fromJson;

  @override
  String get resultImgUrl;
  @override
  String get hairStyleName;
  @override
  @JsonKey(ignore: true)
  _$$EditorResultImageModelImplCopyWith<_$EditorResultImageModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
