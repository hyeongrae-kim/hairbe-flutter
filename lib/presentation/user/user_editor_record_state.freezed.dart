// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_editor_record_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$UserEditorRecordState {
  List<EditorRequestModel> get editorRequests =>
      throw _privateConstructorUsedError;
  List<bool> get editorImgCardLoadings => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $UserEditorRecordStateCopyWith<UserEditorRecordState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserEditorRecordStateCopyWith<$Res> {
  factory $UserEditorRecordStateCopyWith(UserEditorRecordState value,
          $Res Function(UserEditorRecordState) then) =
      _$UserEditorRecordStateCopyWithImpl<$Res, UserEditorRecordState>;
  @useResult
  $Res call(
      {List<EditorRequestModel> editorRequests,
      List<bool> editorImgCardLoadings});
}

/// @nodoc
class _$UserEditorRecordStateCopyWithImpl<$Res,
        $Val extends UserEditorRecordState>
    implements $UserEditorRecordStateCopyWith<$Res> {
  _$UserEditorRecordStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? editorRequests = null,
    Object? editorImgCardLoadings = null,
  }) {
    return _then(_value.copyWith(
      editorRequests: null == editorRequests
          ? _value.editorRequests
          : editorRequests // ignore: cast_nullable_to_non_nullable
              as List<EditorRequestModel>,
      editorImgCardLoadings: null == editorImgCardLoadings
          ? _value.editorImgCardLoadings
          : editorImgCardLoadings // ignore: cast_nullable_to_non_nullable
              as List<bool>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserEditorRecordStateImplCopyWith<$Res>
    implements $UserEditorRecordStateCopyWith<$Res> {
  factory _$$UserEditorRecordStateImplCopyWith(
          _$UserEditorRecordStateImpl value,
          $Res Function(_$UserEditorRecordStateImpl) then) =
      __$$UserEditorRecordStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<EditorRequestModel> editorRequests,
      List<bool> editorImgCardLoadings});
}

/// @nodoc
class __$$UserEditorRecordStateImplCopyWithImpl<$Res>
    extends _$UserEditorRecordStateCopyWithImpl<$Res,
        _$UserEditorRecordStateImpl>
    implements _$$UserEditorRecordStateImplCopyWith<$Res> {
  __$$UserEditorRecordStateImplCopyWithImpl(_$UserEditorRecordStateImpl _value,
      $Res Function(_$UserEditorRecordStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? editorRequests = null,
    Object? editorImgCardLoadings = null,
  }) {
    return _then(_$UserEditorRecordStateImpl(
      editorRequests: null == editorRequests
          ? _value._editorRequests
          : editorRequests // ignore: cast_nullable_to_non_nullable
              as List<EditorRequestModel>,
      editorImgCardLoadings: null == editorImgCardLoadings
          ? _value._editorImgCardLoadings
          : editorImgCardLoadings // ignore: cast_nullable_to_non_nullable
              as List<bool>,
    ));
  }
}

/// @nodoc

class _$UserEditorRecordStateImpl implements _UserEditorRecordState {
  _$UserEditorRecordStateImpl(
      {required final List<EditorRequestModel> editorRequests,
      required final List<bool> editorImgCardLoadings})
      : _editorRequests = editorRequests,
        _editorImgCardLoadings = editorImgCardLoadings;

  final List<EditorRequestModel> _editorRequests;
  @override
  List<EditorRequestModel> get editorRequests {
    if (_editorRequests is EqualUnmodifiableListView) return _editorRequests;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_editorRequests);
  }

  final List<bool> _editorImgCardLoadings;
  @override
  List<bool> get editorImgCardLoadings {
    if (_editorImgCardLoadings is EqualUnmodifiableListView)
      return _editorImgCardLoadings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_editorImgCardLoadings);
  }

  @override
  String toString() {
    return 'UserEditorRecordState(editorRequests: $editorRequests, editorImgCardLoadings: $editorImgCardLoadings)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserEditorRecordStateImpl &&
            const DeepCollectionEquality()
                .equals(other._editorRequests, _editorRequests) &&
            const DeepCollectionEquality()
                .equals(other._editorImgCardLoadings, _editorImgCardLoadings));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_editorRequests),
      const DeepCollectionEquality().hash(_editorImgCardLoadings));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserEditorRecordStateImplCopyWith<_$UserEditorRecordStateImpl>
      get copyWith => __$$UserEditorRecordStateImplCopyWithImpl<
          _$UserEditorRecordStateImpl>(this, _$identity);
}

abstract class _UserEditorRecordState implements UserEditorRecordState {
  factory _UserEditorRecordState(
          {required final List<EditorRequestModel> editorRequests,
          required final List<bool> editorImgCardLoadings}) =
      _$UserEditorRecordStateImpl;

  @override
  List<EditorRequestModel> get editorRequests;
  @override
  List<bool> get editorImgCardLoadings;
  @override
  @JsonKey(ignore: true)
  _$$UserEditorRecordStateImplCopyWith<_$UserEditorRecordStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
