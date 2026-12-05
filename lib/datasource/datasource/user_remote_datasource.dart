import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/network/dio.dart';
import 'package:hairbe_front/domain/model/user/user_create_model.dart';
import 'package:hairbe_front/domain/model/user/user_fcm_update_model.dart';
import 'package:hairbe_front/domain/model/user/user_payment_id_update_model.dart';
import 'package:hairbe_front/env/build_config.dart';
import 'package:retrofit/retrofit.dart';

import 'package:hairbe_front/common/model/base_model.dart';

part 'user_remote_datasource.g.dart';

final userRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final remoteDataSource = UserRemoteDataSource(
    dio,
    baseUrl: '${BuildConfig.instance.getScheme()}${BuildConfig.instance.getHost()}/user',
  );

  return remoteDataSource;
});

@RestApi()
abstract class UserRemoteDataSource {
  factory UserRemoteDataSource(Dio dio, {String baseUrl}) = _UserRemoteDataSource;

  @POST('/create/anonymous')
  Future<Model<String>> getNewUserId(
    @Body() UserCreateModel userCreateModel,
  );

  @GET('/{username}/exists')
  Future<Model<bool>> getUserExistence(
    @Path() String username,
  );

  @POST('/token')
  Future<Model<bool?>> updateUserFCMToken({
    @Body() required UserFCMUpdateModel userFCMUpdateModel,
  });

  @POST('/paymentId')
  Future<Model<bool>> updatePaymentId({
    @Body() required UserPaymentIdUpdateModel userPaymentIdUpdateModel,
  });
}
