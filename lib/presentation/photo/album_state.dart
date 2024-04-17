import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:photo_manager/photo_manager.dart';

part 'album_state.freezed.dart';

@freezed
class AlbumState with _$AlbumState {
  factory AlbumState({
    required List<AssetPathEntity> albums,
    required List<List<AssetEntity>> images,
    required int currentPage,
    required int currentAlbum,
  }) = _AlbumState;
}
