import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/faceshape/repository/report_repository.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userHistoryProvider = StateNotifierProvider((ref) {
  final repository = ref.watch(reportRepositoryProvider);
  final notifier = UserHistoryNotifier(
    repository: repository,
    ref: ref,
  );

  return notifier;
});

class UserHistoryNotifier extends StateNotifier<ModelBase> {
  final ReportRepository repository;
  final Ref ref;

  UserHistoryNotifier({
    required this.repository,
    required this.ref,
  }) : super(ModelLoading());

  getUserFaceHistory() async {
    state = ModelLoading();
    try {
      SharedPreferences pref = await ref.read(prefProvider);
      await pref.reload();
      String? name = pref.getString(USER_NAME_KEY);
      if (name == null) {
        state = ModelError(message: Intl.message('errorMsgUser'));
        return;
      }

      final resp = await repository.getUserFaceHistory(username: name);
      state = resp;
    } catch (e) {
      state = ModelError(message: Intl.message('errorMsgServerDefault'));
    }
  }
}
