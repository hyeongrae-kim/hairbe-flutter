// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EditorState {
  Gender get gender => throw _privateConstructorUsedError;
  String get hairStyleName => throw _privateConstructorUsedError;
  HairType get hairType => throw _privateConstructorUsedError;
  String get originImgPath => throw _privateConstructorUsedError;
  List<EditorThumbnailModel> get editorThumbnailList =>
      throw _privateConstructorUsedError;
  bool get freeGeneration => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EditorStateCopyWith<EditorState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditorStateCopyWith<$Res> {
  factory $EditorStateCopyWith(
          EditorState value, $Res Function(EditorState) then) =
      _$EditorStateCopyWithImpl<$Res, EditorState>;
  @useResult
  $Res call(
      {Gender gender,
      String hairStyleName,
      HairType hairType,
      String originImgPath,
      List<EditorThumbnailModel> editorThumbnailList,
      bool freeGeneration});
}

/// @nodoc
class _$EditorStateCopyWithImpl<$Res, $Val extends EditorState>
    implements $EditorStateCopyWith<$Res> {
  _$EditorStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? gender = null,
    Object? hairStyleName = null,
    Object? hairType = null,
    Object? originImgPath = null,
    Object? editorThumbnailList = null,
    Object? freeGeneration = null,
  }) {
    return _then(_value.copyWith(
      gender: null == gender
          ? _value.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as Gender,
      hairStyleName: null == hairStyleName
          ? _value.hairStyleName
          : hairStyleName // ignore: cast_nullable_to_non_nullable
              as String,
      hairType: null == hairType
          ? _value.hairType
          : hairType // ignore: cast_nullable_to_non_nullable
              as HairType,
      originImgPath: null == originImgPath
          ? _value.originImgPath
          : originImgPath // ignore: cast_nullable_to_non_nullable
              as String,
      editorThumbnailList: null == editorThumbnailList
          ? _value.editorThumbnailList
          : editorThumbnailList // ignore: cast_nullable_to_non_nullable
              as List<EditorThumbnailModel>,
      freeGeneration: null == freeGeneration
          ? _value.freeGeneration
          : freeGeneration // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EditorStateImplCopyWith<$Res>
    implements $EditorStateCopyWith<$Res> {
  factory _$$EditorStateImplCopyWith(
          _$EditorStateImpl value, $Res Function(_$EditorStateImpl) then) =
      __$$EditorStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {Gender gender,
      String hairStyleName,
      HairType hairType,
      String originImgPath,
      List<EditorThumbnailModel> editorThumbnailList,
      bool freeGeneration});
}

/// @nodoc
class __$$EditorStateImplCopyWithImpl<$Res>
    extends _$EditorStateCopyWithImpl<$Res, _$EditorStateImpl>
    implements _$$EditorStateImplCopyWith<$Res> {
  __$$EditorStateImplCopyWithImpl(
      _$EditorStateImpl _value, $Res Function(_$EditorStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? gender = null,
    Object? hairStyleName = null,
    Object? hairType = null,
    Object? originImgPath = null,
    Object? editorThumbnailList = null,
    Object? freeGeneration = null,
  }) {
    return _then(_$EditorStateImpl(
      gender: null == gender
          ? _value.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as Gender,
      hairStyleName: null == hairStyleName
          ? _value.hairStyleName
          : hairStyleName // ignore: cast_nullable_to_non_nullable
              as String,
      hairType: null == hairType
          ? _value.hairType
          : hairType // ignore: cast_nullable_to_non_nullable
              as HairType,
      originImgPath: null == originImgPath
          ? _value.originImgPath
          : originImgPath // ignore: cast_nullable_to_non_nullable
              as String,
      editorThumbnailList: null == editorThumbnailList
          ? _value._editorThumbnailList
          : editorThumbnailList // ignore: cast_nullable_to_non_nullable
              as List<EditorThumbnailModel>,
      freeGeneration: null == freeGeneration
          ? _value.freeGeneration
          : freeGeneration // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$EditorStateImpl implements _EditorState {
  _$EditorStateImpl(
      {required this.gender,
      required this.hairStyleName,
      required this.hairType,
      required this.originImgPath,
      required final List<EditorThumbnailModel> editorThumbnailList,
      required this.freeGeneration})
      : _editorThumbnailList = editorThumbnailList;

  @override
  final Gender gender;
  @override
  final String hairStyleName;
  @override
  final HairType hairType;
  @override
  final String originImgPath;
  final List<EditorThumbnailModel> _editorThumbnailList;
  @override
  List<EditorThumbnailModel> get editorThumbnailList {
    if (_editorThumbnailList is EqualUnmodifiableListView)
      return _editorThumbnailList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_editorThumbnailList);
  }

  @override
  final bool freeGeneration;

  @override
  String toString() {
    return 'EditorState(gender: $gender, hairStyleName: $hairStyleName, hairType: $hairType, originImgPath: $originImgPath, editorThumbnailList: $editorThumbnailList, freeGeneration: $freeGeneration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditorStateImpl &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.hairStyleName, hairStyleName) ||
                other.hairStyleName == hairStyleName) &&
            (identical(other.hairType, hairType) ||
                other.hairType == hairType) &&
            (identical(other.originImgPath, originImgPath) ||
                other.originImgPath == originImgPath) &&
            const DeepCollectionEquality()
                .equals(other._editorThumbnailList, _editorThumbnailList) &&
            (identical(other.freeGeneration, freeGeneration) ||
                other.freeGeneration == freeGeneration));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      gender,
      hairStyleName,
      hairType,
      originImgPath,
      const DeepCollectionEquality().hash(_editorThumbnailList),
      freeGeneration);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EditorStateImplCopyWith<_$EditorStateImpl> get copyWith =>
      __$$EditorStateImplCopyWithImpl<_$EditorStateImpl>(this, _$identity);
}

abstract class _EditorState implements EditorState {
  factory _EditorState(
      {required final Gender gender,
      required final String hairStyleName,
      required final HairType hairType,
      required final String originImgPath,
      required final List<EditorThumbnailModel> editorThumbnailList,
      required final bool freeGeneration}) = _$EditorStateImpl;

  @override
  Gender get gender;
  @override
  String get hairStyleName;
  @override
  HairType get hairType;
  @override
  String get originImgPath;
  @override
  List<EditorThumbnailModel> get editorThumbnailList;
  @override
  bool get freeGeneration;
  @override
  @JsonKey(ignore: true)
  _$$EditorStateImplCopyWith<_$EditorStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
