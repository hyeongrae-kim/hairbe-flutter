import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/repository/photo_repository.dart';
import 'package:hairbe_front/presentation/photo/album_state.dart';
import 'package:photo_manager/photo_manager.dart';

final albumViewModelProvider = AutoDisposeAsyncNotifierProvider<AlbumViewModelNotifier, AlbumState>(AlbumViewModelNotifier.new);

class AlbumViewModelNotifier extends AutoDisposeAsyncNotifier<AlbumState> {
  final int fetchPhotoSize = 20;
  AssetEntity cameraAssetEntity = const AssetEntity(id: 'camera', typeInt: 0, width: 0, height: 0);

  @override
  FutureOr<AlbumState> build() async {
    final PhotoRepository photoRepository = ref.read(photoRepositoryProvider);
    List<List<AssetEntity>> images = [];
    int currentPage = 0;
    int currentAlbum = 0;

    final List<AssetPathEntity> albums = await photoRepository.getAlbums();

    if (albums.isNotEmpty) {
      for (final album in albums) {
        final initImages = await photoRepository.getPhotos(album, page: currentPage, size: fetchPhotoSize);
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

  void setCurrentPageInit() {
    state.whenData((value) {
      state = AsyncValue.data(value.copyWith(currentPage: 0));
    });
  }

  Future<void> getPhotos(int index) async {
    state.whenData((value) async {
      final page = state.requireValue.currentPage + 1;
      final album = state.requireValue.albums[index];
      final images = await ref.read(photoRepositoryProvider).getPhotos(album, page: page, size: fetchPhotoSize);
      state.requireValue.images[index].addAll(images);
      state = AsyncValue.data(value.copyWith(
        currentPage: page,
      ));
    });
  }
}
