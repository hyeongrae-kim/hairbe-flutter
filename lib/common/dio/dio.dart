import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      validateStatus: (statusCode){
        if(statusCode == null){
          return false;
        }
        if(statusCode == 422){ // your http status code
          return true;
        }else{
          return statusCode >= 200 && statusCode < 300;
        }
      },
    ),
  );

  // final storage = ref.watch(secureStorageProvider);
  //
  // dio.interceptors.add(
  //   CustomInterceptor(
  //     storage: storage,
  //     ref: ref,
  //   ),
  // );
  return dio;
});
