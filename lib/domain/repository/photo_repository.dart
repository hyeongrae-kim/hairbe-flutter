import 'package:photo_manager/photo_manager.dart';

abstract interface class PhotoRepository {
  /// 사진이 한 장 이상 있는 앨범 목록
  Future<List<AssetPathEntity>> getAlbums();

  Future<List<AssetEntity>> getPhotos(AssetPathEntity album, {required int page, required int size});
}
