import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/user/model/user_collect_model.dart';
import 'package:hairbe_front/user/model/user_collect_request_model.dart';
import 'package:hairbe_front/user/model/user_create_model.dart';
import 'package:hairbe_front/user/model/user_fcm_update_model.dart';
import 'package:retrofit/retrofit.dart';

import '../../common/model/base_model.dart';

part 'user_repository.g.dart';

final userRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final repository = UserRepository(
    dio,
    baseUrl: 'http://${Env.instance.getHost()}/user',
  );

  return repository;
});

@RestApi()
abstract class UserRepository {
  factory UserRepository(Dio dio, {String baseUrl}) = _UserRepository;

  @POST('/create/anonymous')
  Future<Model<String>> getNewUserId(
    @Body() UserCreateModel userCreateModel,
  );

  @GET('/{username}/exists')
  Future<Model<bool>> getUserExistence(
    @Path() String username,
  );

  @POST('/phoneNumber')
  Future<Model<UserCollectModel>> postUserCollect(
    @Body() UserCollectRequestModel userCollectRequest,
  );

  @POST('/token')
  Future<Model<bool?>> updateUserFCMToken({
    @Body() required UserFCMUpdateModel userFCMUpdateModel,
  });
}
