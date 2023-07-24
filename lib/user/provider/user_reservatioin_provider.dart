import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/user/model/user_collect_request_model.dart';
import 'package:hairbe_front/user/repository/user_repository.dart';

final userReservationProvider = StateNotifierProvider((ref) {
  final repository = ref.watch(userRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);
  final notifier = UserReservationStateNotifier(storage: storage, repository: repository);

  return notifier;
});

class UserReservationStateNotifier extends StateNotifier<ModelBase> {
  final FlutterSecureStorage storage;
  final UserRepository repository;

  UserReservationStateNotifier({
    required this.storage,
    required this.repository,
  }) : super(ModelLoading());

  sendPhoneNumber(String phoneNumber) async {
    try {
      state = ModelLoading();
      String? username = await storage.read(key: "name");
      if (username == null) {
        state = ModelError(message: 'Login Error');
        return;
      }
      UserCollectRequestModel userCollectRequest = UserCollectRequestModel(
        phoneNumber: phoneNumber,
        username: username,
      );
      final resp = await repository.postUserCollect(userCollectRequest);
      state = resp;
    } catch (e) {
      if(e is DioException && e.type==DioExceptionType.badResponse){
        state = ModelError(message: '휴대폰 번호 형식이\n잘못되었습니다.');
      }else {
        state = ModelError(message: 'Network Error');
      }
    }
  }
}
