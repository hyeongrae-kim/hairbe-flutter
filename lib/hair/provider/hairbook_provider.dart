import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/hair/model/hairbook_params_model.dart';
import 'package:hairbe_front/hair/repository/hairbook_repository.dart';

final hairBookParamsProvider = StateProvider<HairBookParamsModel>((ref) => HairBookParamsModel());

final hairBookProvider = StateNotifierProvider((ref) {
  final repository = ref.watch(hairBookRepositoryProvider);
  final hairBookParams = ref.watch(hairBookParamsProvider);
  final notifier = HairBookStateNotifier(
    repository: repository,
    hairBookParams: hairBookParams,
  );

  return notifier;
});

class HairBookStateNotifier extends StateNotifier<ModelBase> {
  final HairBookRepository repository;
  final HairBookParamsModel hairBookParams;

  HairBookStateNotifier({
    required this.repository,
    required this.hairBookParams,
  }) : super(ModelLoading()) {
    getHairBook();
  }

  getHairBook() async {
    try {
      state = ModelLoading();

      final resp = await repository.getHairBook(
        hairBookParams.hairLength,
        hairBookParams.layered,
        hairBookParams.perm,
        hairBookParams.bang,
      );

      if (resp.data == null) {
        state = ModelError(message: '헤어북 정보를 가져오는데 실패했어요.');
        return;
      }
      state = resp;
    } catch (e) {
      state = ModelError(message: '헤어북 정보를 가져오는데 실패했어요.');
    }
  }
}
