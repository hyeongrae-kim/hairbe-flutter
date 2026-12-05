import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/core/storage/storages.dart';
import 'package:hairbe_front/datasource/datasource/app_info_local_datasource.dart';
import 'package:hairbe_front/datasource/datasource/app_info_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/editor_image_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/editor_local_datasource.dart';
import 'package:hairbe_front/datasource/datasource/editor_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/face_analysis_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/payment_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/photo_local_datasource.dart';
import 'package:hairbe_front/datasource/datasource/report_remote_datasource.dart';
import 'package:hairbe_front/datasource/datasource/user_local_datasource.dart';
import 'package:hairbe_front/datasource/datasource/user_remote_datasource.dart';
import 'package:hairbe_front/datasource/repository/app_info_repository_impl.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/datasource/repository/face_shape_repository_impl.dart';
import 'package:hairbe_front/datasource/repository/payment_repository_impl.dart';
import 'package:hairbe_front/datasource/repository/photo_repository_impl.dart';
import 'package:hairbe_front/datasource/repository/user_repository_impl.dart';
import 'package:hairbe_front/domain/repository/app_info_repository.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';
import 'package:hairbe_front/domain/repository/face_shape_repository.dart';
import 'package:hairbe_front/domain/repository/payment_repository.dart';
import 'package:hairbe_front/domain/repository/photo_repository.dart';
import 'package:hairbe_front/domain/repository/user_repository.dart';

/// Repository 구현체는 여기서만 조립한다.
/// presentation은 이 provider를 통해 domain의 Repository 인터페이스 타입만 사용한다.

final editorRepositoryProvider = Provider<EditorRepository>((ref) {
  return EditorRepositoryImpl(
    ref.watch(editorLocalDataSourceProvider),
    ref.watch(editorRemoteDataSourceProvider),
    ref.watch(editorImageRemoteDataSourceProvider),
    ref.watch(firebaseRemoteConfigProvider).requireValue,
  );
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(ref.watch(paymentRemoteDataSourceProvider));
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(
    ref.watch(userLocalDataSourceProvider),
    ref.watch(userRemoteDataSourceProvider),
  );
});

final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  return PhotoRepositoryImpl(ref.watch(photoLocalDataSourceProvider));
});

final appInfoRepositoryProvider = Provider<AppInfoRepository>((ref) {
  return AppInfoRepositoryImpl(
    ref.watch(appInfoRemoteDataSourceProvider),
    ref.watch(appInfoLocalDataSourceProvider),
  );
});

final faceShapeRepositoryProvider = Provider<FaceShapeRepository>((ref) {
  return FaceShapeRepositoryImpl(
    ref.watch(faceAnalysisRemoteDataSourceProvider),
    ref.watch(reportRemoteDataSourceProvider),
  );
});
