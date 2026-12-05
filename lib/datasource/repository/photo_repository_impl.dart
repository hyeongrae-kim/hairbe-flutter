import 'package:hairbe_front/datasource/datasource/photo_local_datasource.dart';
import 'package:hairbe_front/domain/repository/photo_repository.dart';
import 'package:photo_manager/photo_manager.dart';

class PhotoRepositoryImpl implements PhotoRepository {
  final PhotoLocalDataSource _photoLocalDataSource;

  PhotoRepositoryImpl(this._photoLocalDataSource);

  @override
  Future<List<AssetPathEntity>> getAlbums() async => await _photoLocalDataSource.getAlbums();

  @override
  Future<List<AssetEntity>> getPhotos(AssetPathEntity album, {required int page, required int size}) async =>
      await _photoLocalDataSource.getPhotos(album, page: page, size: size);
}
