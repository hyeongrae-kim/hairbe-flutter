import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/datasource/repository/editor_repository_impl.dart';
import 'package:hairbe_front/datasource/repository/payment_repository_impl.dart';
import 'package:hairbe_front/domain/repository/editor_repository.dart';
import 'package:hairbe_front/domain/repository/payment_repository.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';

final editorServiceProvider = Provider((ref) {
  EditorRepository editorRepository = ref.watch(editorRepositoryProvider);
  UserRepositoryImpl userRepositoryImpl = ref.watch(userRepositoryImplProvider);
  PaymentRepository paymentRepository = ref.watch(paymentRepositoryProvider);

  return EditorService(
    editorRepository,
    userRepositoryImpl,
    paymentRepository,
  );
});

class EditorService {
  final EditorRepository editorRepository;
  final UserRepositoryImpl userRepositoryImpl;
  final PaymentRepository paymentRepository;
  bool isFreeGeneration = false;
  Gender gender = Gender.women;
  String originalImageName = '';

  EditorService(
    this.editorRepository,
    this.userRepositoryImpl,
    this.paymentRepository,
  );
}
