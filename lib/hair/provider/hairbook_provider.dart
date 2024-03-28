import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/hair/datasource/hairbook_remote_data_source.dart';
import 'package:hairbe_front/hair/model/hairbook_params_model.dart';

final hairBookParamsProvider = StateProvider<HairBookParamsModel>((ref) => HairBookParamsModel());

final hairBookProvider = StateNotifierProvider((ref) {
  final remoteDataSource = ref.watch(hairBookRemoteDataSourceProvider);
  final hairBookParams = ref.watch(hairBookParamsProvider);
  final notifier = HairBookStateNotifier(
    remoteDataSource: remoteDataSource,
    hairBookParams: hairBookParams,
  );

  return notifier;
});

class HairBookStateNotifier extends StateNotifier<ModelBase> {
  final HairBookRemoteDataSource remoteDataSource;
  final HairBookParamsModel hairBookParams;

  HairBookStateNotifier({
    required this.remoteDataSource,
    required this.hairBookParams,
  }) : super(ModelLoading()) {
    getHairBook();
  }

  getHairBook() async {
    try {
      state = ModelLoading();

      final resp = await remoteDataSource.getHairBook(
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
