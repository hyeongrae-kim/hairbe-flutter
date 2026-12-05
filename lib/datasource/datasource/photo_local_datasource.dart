import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

final photoLocalDataSourceProvider = Provider((ref) => PhotoLocalDataSource());

/// 기기 사진첩(photo_manager)에 접근한다.
class PhotoLocalDataSource {
  /// 사진이 한 장 이상 있는 앨범 목록
  Future<List<AssetPathEntity>> getAlbums() async {
    final List<AssetPathEntity> albums = [];
    final List<AssetPathEntity> assetPathList = await PhotoManager.getAssetPathList(type: RequestType.image);

    /// 사진 없는 빈 앨범 걸러내기
    for (final asset in assetPathList) {
      final int count = await asset.assetCountAsync;
      if (count != 0) {
        albums.add(asset);
      }
    }
    return albums;
  }

  Future<List<AssetEntity>> getPhotos(AssetPathEntity album, {required int page, required int size}) async {
    return await album.getAssetListPaged(page: page, size: size);
  }
}
