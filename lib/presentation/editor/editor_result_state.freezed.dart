// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_result_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EditorResultState {
  List<EditorRequestResultModel>? get resultImages =>
      throw _privateConstructorUsedError;
  String get originImgPath => throw _privateConstructorUsedError;
  bool get freeGeneration => throw _privateConstructorUsedError;
  bool get hasResult => throw _privateConstructorUsedError;
  double get imgRatio => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EditorResultStateCopyWith<EditorResultState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditorResultStateCopyWith<$Res> {
  factory $EditorResultStateCopyWith(
          EditorResultState value, $Res Function(EditorResultState) then) =
      _$EditorResultStateCopyWithImpl<$Res, EditorResultState>;
  @useResult
  $Res call(
      {List<EditorRequestResultModel>? resultImages,
      String originImgPath,
      bool freeGeneration,
      bool hasResult,
      double imgRatio});
}

/// @nodoc
class _$EditorResultStateCopyWithImpl<$Res, $Val extends EditorResultState>
    implements $EditorResultStateCopyWith<$Res> {
  _$EditorResultStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resultImages = freezed,
    Object? originImgPath = null,
    Object? freeGeneration = null,
    Object? hasResult = null,
    Object? imgRatio = null,
  }) {
    return _then(_value.copyWith(
      resultImages: freezed == resultImages
          ? _value.resultImages
          : resultImages // ignore: cast_nullable_to_non_nullable
              as List<EditorRequestResultModel>?,
      originImgPath: null == originImgPath
          ? _value.originImgPath
          : originImgPath // ignore: cast_nullable_to_non_nullable
              as String,
      freeGeneration: null == freeGeneration
          ? _value.freeGeneration
          : freeGeneration // ignore: cast_nullable_to_non_nullable
              as bool,
      hasResult: null == hasResult
          ? _value.hasResult
          : hasResult // ignore: cast_nullable_to_non_nullable
              as bool,
      imgRatio: null == imgRatio
          ? _value.imgRatio
          : imgRatio // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EditorResultStateImplCopyWith<$Res>
    implements $EditorResultStateCopyWith<$Res> {
  factory _$$EditorResultStateImplCopyWith(_$EditorResultStateImpl value,
          $Res Function(_$EditorResultStateImpl) then) =
      __$$EditorResultStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<EditorRequestResultModel>? resultImages,
      String originImgPath,
      bool freeGeneration,
      bool hasResult,
      double imgRatio});
}

/// @nodoc
class __$$EditorResultStateImplCopyWithImpl<$Res>
    extends _$EditorResultStateCopyWithImpl<$Res, _$EditorResultStateImpl>
    implements _$$EditorResultStateImplCopyWith<$Res> {
  __$$EditorResultStateImplCopyWithImpl(_$EditorResultStateImpl _value,
      $Res Function(_$EditorResultStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resultImages = freezed,
    Object? originImgPath = null,
    Object? freeGeneration = null,
    Object? hasResult = null,
    Object? imgRatio = null,
  }) {
    return _then(_$EditorResultStateImpl(
      resultImages: freezed == resultImages
          ? _value._resultImages
          : resultImages // ignore: cast_nullable_to_non_nullable
              as List<EditorRequestResultModel>?,
      originImgPath: null == originImgPath
          ? _value.originImgPath
          : originImgPath // ignore: cast_nullable_to_non_nullable
              as String,
      freeGeneration: null == freeGeneration
          ? _value.freeGeneration
          : freeGeneration // ignore: cast_nullable_to_non_nullable
              as bool,
      hasResult: null == hasResult
          ? _value.hasResult
          : hasResult // ignore: cast_nullable_to_non_nullable
              as bool,
      imgRatio: null == imgRatio
          ? _value.imgRatio
          : imgRatio // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$EditorResultStateImpl implements _EditorResultState {
  _$EditorResultStateImpl(
      {required final List<EditorRequestResultModel>? resultImages,
      required this.originImgPath,
      required this.freeGeneration,
      required this.hasResult,
      required this.imgRatio})
      : _resultImages = resultImages;

  final List<EditorRequestResultModel>? _resultImages;
  @override
  List<EditorRequestResultModel>? get resultImages {
    final value = _resultImages;
    if (value == null) return null;
    if (_resultImages is EqualUnmodifiableListView) return _resultImages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String originImgPath;
  @override
  final bool freeGeneration;
  @override
  final bool hasResult;
  @override
  final double imgRatio;

  @override
  String toString() {
    return 'EditorResultState(resultImages: $resultImages, originImgPath: $originImgPath, freeGeneration: $freeGeneration, hasResult: $hasResult, imgRatio: $imgRatio)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditorResultStateImpl &&
            const DeepCollectionEquality()
                .equals(other._resultImages, _resultImages) &&
            (identical(other.originImgPath, originImgPath) ||
                other.originImgPath == originImgPath) &&
            (identical(other.freeGeneration, freeGeneration) ||
                other.freeGeneration == freeGeneration) &&
            (identical(other.hasResult, hasResult) ||
                other.hasResult == hasResult) &&
            (identical(other.imgRatio, imgRatio) ||
                other.imgRatio == imgRatio));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_resultImages),
      originImgPath,
      freeGeneration,
      hasResult,
      imgRatio);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EditorResultStateImplCopyWith<_$EditorResultStateImpl> get copyWith =>
      __$$EditorResultStateImplCopyWithImpl<_$EditorResultStateImpl>(
          this, _$identity);
}

abstract class _EditorResultState implements EditorResultState {
  factory _EditorResultState(
      {required final List<EditorRequestResultModel>? resultImages,
      required final String originImgPath,
      required final bool freeGeneration,
      required final bool hasResult,
      required final double imgRatio}) = _$EditorResultStateImpl;

  @override
  List<EditorRequestResultModel>? get resultImages;
  @override
  String get originImgPath;
  @override
  bool get freeGeneration;
  @override
  bool get hasResult;
  @override
  double get imgRatio;
  @override
  @JsonKey(ignore: true)
  _$$EditorResultStateImplCopyWith<_$EditorResultStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
