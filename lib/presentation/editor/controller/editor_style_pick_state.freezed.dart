// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_style_pick_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EditorStylePickState {
  List<EditorThumbnailModel> get thumbnailImages =>
      throw _privateConstructorUsedError;
  List<bool> get selected => throw _privateConstructorUsedError;
  int get countSelected => throw _privateConstructorUsedError;
  bool get maxSelect => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EditorStylePickStateCopyWith<EditorStylePickState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditorStylePickStateCopyWith<$Res> {
  factory $EditorStylePickStateCopyWith(EditorStylePickState value,
          $Res Function(EditorStylePickState) then) =
      _$EditorStylePickStateCopyWithImpl<$Res, EditorStylePickState>;
  @useResult
  $Res call(
      {List<EditorThumbnailModel> thumbnailImages,
      List<bool> selected,
      int countSelected,
      bool maxSelect});
}

/// @nodoc
class _$EditorStylePickStateCopyWithImpl<$Res,
        $Val extends EditorStylePickState>
    implements $EditorStylePickStateCopyWith<$Res> {
  _$EditorStylePickStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? thumbnailImages = null,
    Object? selected = null,
    Object? countSelected = null,
    Object? maxSelect = null,
  }) {
    return _then(_value.copyWith(
      thumbnailImages: null == thumbnailImages
          ? _value.thumbnailImages
          : thumbnailImages // ignore: cast_nullable_to_non_nullable
              as List<EditorThumbnailModel>,
      selected: null == selected
          ? _value.selected
          : selected // ignore: cast_nullable_to_non_nullable
              as List<bool>,
      countSelected: null == countSelected
          ? _value.countSelected
          : countSelected // ignore: cast_nullable_to_non_nullable
              as int,
      maxSelect: null == maxSelect
          ? _value.maxSelect
          : maxSelect // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EditorStylePickStateImplCopyWith<$Res>
    implements $EditorStylePickStateCopyWith<$Res> {
  factory _$$EditorStylePickStateImplCopyWith(_$EditorStylePickStateImpl value,
          $Res Function(_$EditorStylePickStateImpl) then) =
      __$$EditorStylePickStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<EditorThumbnailModel> thumbnailImages,
      List<bool> selected,
      int countSelected,
      bool maxSelect});
}

/// @nodoc
class __$$EditorStylePickStateImplCopyWithImpl<$Res>
    extends _$EditorStylePickStateCopyWithImpl<$Res, _$EditorStylePickStateImpl>
    implements _$$EditorStylePickStateImplCopyWith<$Res> {
  __$$EditorStylePickStateImplCopyWithImpl(_$EditorStylePickStateImpl _value,
      $Res Function(_$EditorStylePickStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? thumbnailImages = null,
    Object? selected = null,
    Object? countSelected = null,
    Object? maxSelect = null,
  }) {
    return _then(_$EditorStylePickStateImpl(
      thumbnailImages: null == thumbnailImages
          ? _value._thumbnailImages
          : thumbnailImages // ignore: cast_nullable_to_non_nullable
              as List<EditorThumbnailModel>,
      selected: null == selected
          ? _value._selected
          : selected // ignore: cast_nullable_to_non_nullable
              as List<bool>,
      countSelected: null == countSelected
          ? _value.countSelected
          : countSelected // ignore: cast_nullable_to_non_nullable
              as int,
      maxSelect: null == maxSelect
          ? _value.maxSelect
          : maxSelect // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$EditorStylePickStateImpl implements _EditorStylePickState {
  _$EditorStylePickStateImpl(
      {required final List<EditorThumbnailModel> thumbnailImages,
      required final List<bool> selected,
      required this.countSelected,
      required this.maxSelect})
      : _thumbnailImages = thumbnailImages,
        _selected = selected;

  final List<EditorThumbnailModel> _thumbnailImages;
  @override
  List<EditorThumbnailModel> get thumbnailImages {
    if (_thumbnailImages is EqualUnmodifiableListView) return _thumbnailImages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_thumbnailImages);
  }

  final List<bool> _selected;
  @override
  List<bool> get selected {
    if (_selected is EqualUnmodifiableListView) return _selected;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_selected);
  }

  @override
  final int countSelected;
  @override
  final bool maxSelect;

  @override
  String toString() {
    return 'EditorStylePickState(thumbnailImages: $thumbnailImages, selected: $selected, countSelected: $countSelected, maxSelect: $maxSelect)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditorStylePickStateImpl &&
            const DeepCollectionEquality()
                .equals(other._thumbnailImages, _thumbnailImages) &&
            const DeepCollectionEquality().equals(other._selected, _selected) &&
            (identical(other.countSelected, countSelected) ||
                other.countSelected == countSelected) &&
            (identical(other.maxSelect, maxSelect) ||
                other.maxSelect == maxSelect));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_thumbnailImages),
      const DeepCollectionEquality().hash(_selected),
      countSelected,
      maxSelect);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EditorStylePickStateImplCopyWith<_$EditorStylePickStateImpl>
      get copyWith =>
          __$$EditorStylePickStateImplCopyWithImpl<_$EditorStylePickStateImpl>(
              this, _$identity);
}

abstract class _EditorStylePickState implements EditorStylePickState {
  factory _EditorStylePickState(
      {required final List<EditorThumbnailModel> thumbnailImages,
      required final List<bool> selected,
      required final int countSelected,
      required final bool maxSelect}) = _$EditorStylePickStateImpl;

  @override
  List<EditorThumbnailModel> get thumbnailImages;
  @override
  List<bool> get selected;
  @override
  int get countSelected;
  @override
  bool get maxSelect;
  @override
  @JsonKey(ignore: true)
  _$$EditorStylePickStateImplCopyWith<_$EditorStylePickStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
