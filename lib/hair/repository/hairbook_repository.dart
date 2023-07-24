import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import 'package:riverpod/riverpod.dart';

import '../model/hairbook_model.dart';

part 'hairbook_repository.g.dart';

final hairBookRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final repository = HairBookRepository(dio, baseUrl: 'http://${Env.instance.getHost()}/hairBook');

  return repository;
});

@RestApi()
abstract class HairBookRepository {
  factory HairBookRepository(Dio dio, {String baseUrl}) = _HairBookRepository;

  @GET('')
  Future<Model<List<HairBookModel>>> getHairBook(
    @Query("hairLength") String? hairLength,
    @Query("layered") String? layered,
    @Query("perm") String? perm,
    @Query("bang") String? bang,
  );
}
