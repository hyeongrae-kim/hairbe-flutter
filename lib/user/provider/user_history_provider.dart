import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/faceshape/repository/report_repository.dart';

final userHistoryProvider = StateNotifierProvider((ref) {
  final storage = ref.watch(secureStorageProvider);
  final repository = ref.watch(reportRepositoryProvider);
  final notifier = UserHistoryNotifier(
    storage: storage,
    repository: repository,
  );

  return notifier;
});

class UserHistoryNotifier extends StateNotifier<ModelBase> {
  final FlutterSecureStorage storage;
  final ReportRepository repository;

  UserHistoryNotifier({
    required this.storage,
    required this.repository,
  }) : super(ModelLoading());

  getUserFaceHistory() async {
    state = ModelLoading();
    try {
      String? name = await storage.read(key: "name");
      if (name == null) {
        state = ModelError(message: 'User Info Error');
        return;
      }

      final resp = await repository.getUserFaceHistory(username: name);
      state = resp;
    } catch (e) {
      state = ModelError(message: 'Server Error');
    }
  }
}
