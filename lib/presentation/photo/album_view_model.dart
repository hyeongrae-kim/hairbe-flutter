import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/presentation/photo/album_state.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

final albumViewModelProvider = AutoDisposeAsyncNotifierProvider<AlbumViewModelNotifier, AlbumState>(AlbumViewModelNotifier.new);

class AlbumViewModelNotifier extends AutoDisposeAsyncNotifier<AlbumState> {
  final int fetchPhotoSize = 20;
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
        final initImages = await album.getAssetListPaged(page: currentPage, size: fetchPhotoSize);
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

  void setCurrentPageInit(){
    state.whenData((value) {
      state = AsyncValue.data(value.copyWith(currentPage: 0));
    });
  }

  Future<void> getPhotos(int index) async {
    state.whenData((value) async {
      final page = state.requireValue.currentPage+1;
      final album = state.requireValue.albums[index];
      final images = await album.getAssetListPaged(page: page, size: fetchPhotoSize);
      state.requireValue.images[index].addAll(images);
      state = AsyncValue.data(value.copyWith(
        currentPage: page,
      ));
    });
  }
}
