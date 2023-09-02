import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/hairediter/model/hair_editer_request_model.dart';
import 'package:hairbe_front/hairediter/repository/hair_editer_repository.dart';

final hairEditerRequestProvider = StateProvider<HairEditerRequestModel?>((ref) => null);

final hairEditerProvider = StateNotifierProvider((ref) {
  final repository = ref.watch(hairEditerRepositoryProvider);
  final hairEditerRequest = ref.watch(hairEditerRequestProvider);
  final notifier = HairEditerStateNotifier(
    repository: repository,
    hairEditerRequest: hairEditerRequest,
  );

  return notifier;
});

class HairEditerStateNotifier extends StateNotifier<ModelBase> {
  final HairEditerRepository repository;
  final HairEditerRequestModel? hairEditerRequest;

  HairEditerStateNotifier({
    required this.repository,
    required this.hairEditerRequest,
  }) : super(ModelLoading());

  getResultImg() async {
    try {
      state = ModelLoading();
      if(hairEditerRequest==null){
        state = ModelError(message: '이미지 생성에 실패했어요');
        return;
      }
      final resp = await repository.getCompositeBangImg(
        originalImg: hairEditerRequest!.originalImg,
        cannyImg: hairEditerRequest!.cannyImg,
        maskImg: hairEditerRequest!.maskImg,
      );

      if(resp.data==null || resp.error!=null){
        state = ModelError(message: '이미지 생성에 실패했어요');
        return;
      }
      state = resp;
    } catch (e) {
      state = ModelError(message: '이미지 생성에 실패했어요');
    }
  }
}
