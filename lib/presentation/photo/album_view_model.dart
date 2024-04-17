import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/presentation/photo/album_state.dart';
import 'package:photo_manager/photo_manager.dart';

final albumViewModelProvider = AutoDisposeAsyncNotifierProvider<AlbumViewModelNotifier, AlbumState>(AlbumViewModelNotifier.new);

class AlbumViewModelNotifier extends AutoDisposeAsyncNotifier<AlbumState> {
  final int getPhotoSize = 20;
  AssetEntity cameraAssetEntity = const AssetEntity(id: 'camera', typeInt: 0, width: 0, height: 0);

  @override
  FutureOr<AlbumState> build() async {
    List<AssetPathEntity> albums = [];
    List<List<AssetEntity>> images = [];
    int currentPage = 0;
    int currentAlbum=0;

    final List<AssetPathEntity> assetPathList = await PhotoManager.getAssetPathList(
      type: RequestType.image,
    );

    /// 사진 없는 빈 앨범 걸러내기
    for (final asset in assetPathList) {
      final int count = await asset.assetCountAsync;
      if (count != 0) {
        albums.add(asset);
      }
    }

    if (albums.isNotEmpty) {
      for(final album in albums){
        final initImages = await album.getAssetListPaged(page: currentPage, size: getPhotoSize);
        initImages.insert(0, cameraAssetEntity);
        images.add(initImages);
      }
      return AlbumState(
        albums: albums,
        images: images,
        currentPage: currentPage,
        currentAlbum: currentAlbum,
      );
    } else {
      return AlbumState(
        albums: [],
        images: [],
        currentPage: 0,
        currentAlbum: 0,
      );
    }
  }

  void changeCurrentAlbum(int idx) {
    state.whenData((value) {
      state = AsyncValue.data(value.copyWith(
        currentAlbum: idx,
      ));
    });
  }

  Future<void> getPhotos(AssetPathEntity album, {bool changeAlbum = false, int? index}) async {

    state = const AsyncValue.loading();

    if (changeAlbum) {

    } else {

    }
  }
}
