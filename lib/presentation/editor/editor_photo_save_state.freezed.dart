// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_photo_save_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EditorPhotoSaveState {
  double get progressValue => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  bool get canPop => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EditorPhotoSaveStateCopyWith<EditorPhotoSaveState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditorPhotoSaveStateCopyWith<$Res> {
  factory $EditorPhotoSaveStateCopyWith(EditorPhotoSaveState value,
          $Res Function(EditorPhotoSaveState) then) =
      _$EditorPhotoSaveStateCopyWithImpl<$Res, EditorPhotoSaveState>;
  @useResult
  $Res call({double progressValue, String message, bool canPop});
}

/// @nodoc
class _$EditorPhotoSaveStateCopyWithImpl<$Res,
        $Val extends EditorPhotoSaveState>
    implements $EditorPhotoSaveStateCopyWith<$Res> {
  _$EditorPhotoSaveStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? progressValue = null,
    Object? message = null,
    Object? canPop = null,
  }) {
    return _then(_value.copyWith(
      progressValue: null == progressValue
          ? _value.progressValue
          : progressValue // ignore: cast_nullable_to_non_nullable
              as double,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      canPop: null == canPop
          ? _value.canPop
          : canPop // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EditorPhotoSaveStateImplCopyWith<$Res>
    implements $EditorPhotoSaveStateCopyWith<$Res> {
  factory _$$EditorPhotoSaveStateImplCopyWith(_$EditorPhotoSaveStateImpl value,
          $Res Function(_$EditorPhotoSaveStateImpl) then) =
      __$$EditorPhotoSaveStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({double progressValue, String message, bool canPop});
}

/// @nodoc
class __$$EditorPhotoSaveStateImplCopyWithImpl<$Res>
    extends _$EditorPhotoSaveStateCopyWithImpl<$Res, _$EditorPhotoSaveStateImpl>
    implements _$$EditorPhotoSaveStateImplCopyWith<$Res> {
  __$$EditorPhotoSaveStateImplCopyWithImpl(_$EditorPhotoSaveStateImpl _value,
      $Res Function(_$EditorPhotoSaveStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? progressValue = null,
    Object? message = null,
    Object? canPop = null,
  }) {
    return _then(_$EditorPhotoSaveStateImpl(
      progressValue: null == progressValue
          ? _value.progressValue
          : progressValue // ignore: cast_nullable_to_non_nullable
              as double,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      canPop: null == canPop
          ? _value.canPop
          : canPop // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$EditorPhotoSaveStateImpl implements _EditorPhotoSaveState {
  _$EditorPhotoSaveStateImpl(
      {required this.progressValue,
      required this.message,
      required this.canPop});

  @override
  final double progressValue;
  @override
  final String message;
  @override
  final bool canPop;

  @override
  String toString() {
    return 'EditorPhotoSaveState(progressValue: $progressValue, message: $message, canPop: $canPop)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditorPhotoSaveStateImpl &&
            (identical(other.progressValue, progressValue) ||
                other.progressValue == progressValue) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.canPop, canPop) || other.canPop == canPop));
  }

  @override
  int get hashCode => Object.hash(runtimeType, progressValue, message, canPop);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EditorPhotoSaveStateImplCopyWith<_$EditorPhotoSaveStateImpl>
      get copyWith =>
          __$$EditorPhotoSaveStateImplCopyWithImpl<_$EditorPhotoSaveStateImpl>(
              this, _$identity);
}

abstract class _EditorPhotoSaveState implements EditorPhotoSaveState {
  factory _EditorPhotoSaveState(
      {required final double progressValue,
      required final String message,
      required final bool canPop}) = _$EditorPhotoSaveStateImpl;

  @override
  double get progressValue;
  @override
  String get message;
  @override
  bool get canPop;
  @override
  @JsonKey(ignore: true)
  _$$EditorPhotoSaveStateImplCopyWith<_$EditorPhotoSaveStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
