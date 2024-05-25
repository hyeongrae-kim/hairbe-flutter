import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import 'package:riverpod/riverpod.dart';

import '../model/hairbook_model.dart';

part 'hairbook_remote_data_source.g.dart';

final hairBookRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final remoteDataSource = HairBookRemoteDataSource(dio, baseUrl: '${Env.instance.getScheme()}${Env.instance.getHost()}/hairBook');

  return remoteDataSource;
});

@RestApi()
abstract class HairBookRemoteDataSource {
  factory HairBookRemoteDataSource(Dio dio, {String baseUrl}) = _HairBookRemoteDataSource;

  @GET('')
  Future<Model<List<HairBookModel>>> getHairBook(
    @Query("hairLength") String? hairLength,
    @Query("layered") String? layered,
    @Query("perm") String? perm,
    @Query("bang") String? bang,
  );
}
