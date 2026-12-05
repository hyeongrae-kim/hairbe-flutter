// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'album_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AlbumState {
  List<AssetPathEntity> get albums => throw _privateConstructorUsedError;
  List<List<AssetEntity>> get images => throw _privateConstructorUsedError;
  int get currentPage => throw _privateConstructorUsedError;
  int get currentAlbum => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $AlbumStateCopyWith<AlbumState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AlbumStateCopyWith<$Res> {
  factory $AlbumStateCopyWith(
          AlbumState value, $Res Function(AlbumState) then) =
      _$AlbumStateCopyWithImpl<$Res, AlbumState>;
  @useResult
  $Res call(
      {List<AssetPathEntity> albums,
      List<List<AssetEntity>> images,
      int currentPage,
      int currentAlbum});
}

/// @nodoc
class _$AlbumStateCopyWithImpl<$Res, $Val extends AlbumState>
    implements $AlbumStateCopyWith<$Res> {
  _$AlbumStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? albums = null,
    Object? images = null,
    Object? currentPage = null,
    Object? currentAlbum = null,
  }) {
    return _then(_value.copyWith(
      albums: null == albums
          ? _value.albums
          : albums // ignore: cast_nullable_to_non_nullable
              as List<AssetPathEntity>,
      images: null == images
          ? _value.images
          : images // ignore: cast_nullable_to_non_nullable
              as List<List<AssetEntity>>,
      currentPage: null == currentPage
          ? _value.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      currentAlbum: null == currentAlbum
          ? _value.currentAlbum
          : currentAlbum // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AlbumStateImplCopyWith<$Res>
    implements $AlbumStateCopyWith<$Res> {
  factory _$$AlbumStateImplCopyWith(
          _$AlbumStateImpl value, $Res Function(_$AlbumStateImpl) then) =
      __$$AlbumStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<AssetPathEntity> albums,
      List<List<AssetEntity>> images,
      int currentPage,
      int currentAlbum});
}

/// @nodoc
class __$$AlbumStateImplCopyWithImpl<$Res>
    extends _$AlbumStateCopyWithImpl<$Res, _$AlbumStateImpl>
    implements _$$AlbumStateImplCopyWith<$Res> {
  __$$AlbumStateImplCopyWithImpl(
      _$AlbumStateImpl _value, $Res Function(_$AlbumStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? albums = null,
    Object? images = null,
    Object? currentPage = null,
    Object? currentAlbum = null,
  }) {
    return _then(_$AlbumStateImpl(
      albums: null == albums
          ? _value._albums
          : albums // ignore: cast_nullable_to_non_nullable
              as List<AssetPathEntity>,
      images: null == images
          ? _value._images
          : images // ignore: cast_nullable_to_non_nullable
              as List<List<AssetEntity>>,
      currentPage: null == currentPage
          ? _value.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      currentAlbum: null == currentAlbum
          ? _value.currentAlbum
          : currentAlbum // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$AlbumStateImpl implements _AlbumState {
  _$AlbumStateImpl(
      {required final List<AssetPathEntity> albums,
      required final List<List<AssetEntity>> images,
      required this.currentPage,
      required this.currentAlbum})
      : _albums = albums,
        _images = images;

  final List<AssetPathEntity> _albums;
  @override
  List<AssetPathEntity> get albums {
    if (_albums is EqualUnmodifiableListView) return _albums;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_albums);
  }

  final List<List<AssetEntity>> _images;
  @override
  List<List<AssetEntity>> get images {
    if (_images is EqualUnmodifiableListView) return _images;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_images);
  }

  @override
  final int currentPage;
  @override
  final int currentAlbum;

  @override
  String toString() {
    return 'AlbumState(albums: $albums, images: $images, currentPage: $currentPage, currentAlbum: $currentAlbum)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AlbumStateImpl &&
            const DeepCollectionEquality().equals(other._albums, _albums) &&
            const DeepCollectionEquality().equals(other._images, _images) &&
            (identical(other.currentPage, currentPage) ||
                other.currentPage == currentPage) &&
            (identical(other.currentAlbum, currentAlbum) ||
                other.currentAlbum == currentAlbum));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_albums),
      const DeepCollectionEquality().hash(_images),
      currentPage,
      currentAlbum);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AlbumStateImplCopyWith<_$AlbumStateImpl> get copyWith =>
      __$$AlbumStateImplCopyWithImpl<_$AlbumStateImpl>(this, _$identity);
}

abstract class _AlbumState implements AlbumState {
  factory _AlbumState(
      {required final List<AssetPathEntity> albums,
      required final List<List<AssetEntity>> images,
      required final int currentPage,
      required final int currentAlbum}) = _$AlbumStateImpl;

  @override
  List<AssetPathEntity> get albums;
  @override
  List<List<AssetEntity>> get images;
  @override
  int get currentPage;
  @override
  int get currentAlbum;
  @override
  @JsonKey(ignore: true)
  _$$AlbumStateImplCopyWith<_$AlbumStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
