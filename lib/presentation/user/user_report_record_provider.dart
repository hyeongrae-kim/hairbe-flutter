import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/faceshape/model/face_shape_report_history_model.dart';
import 'package:hairbe_front/faceshape/repository/face_shape_repository_impl.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/repository/user_repository.dart';

final userReportRecordProvider = AsyncNotifierProvider<UserReportRecordNotifier, List<FaceShapeReportHistoryModel>>(UserReportRecordNotifier.new);

class UserReportRecordNotifier extends AsyncNotifier<List<FaceShapeReportHistoryModel>>{
  Future<List<FaceShapeReportHistoryModel>> fetchData() async {
    FaceShapeRepositoryImpl faceShapeRepository = ref.read(faceShapeRepositoryProvider);
    UserRepository userRepository = ref.read(userRepositoryProvider);

    String? uuid = userRepository.getLocalUserUuid();
    if(uuid==null){
      throw Exception("user info error");
    }
    final resp = await faceShapeRepository.getUserFaceHistory(uuid);
    if(resp.data==null || !resp.success){
      throw Exception("server error");
    }

    return resp.data!;
  }

  @override
  Future<List<FaceShapeReportHistoryModel>> build() async {
    return await fetchData();
  }

  Future<void> reloadData() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return await fetchData();
    });
  }
}