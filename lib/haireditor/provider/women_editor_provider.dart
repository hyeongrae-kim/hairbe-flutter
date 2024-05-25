import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/repository/app_info_repository_impl.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/haireditor/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_upload_url_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_woman_request_model.dart';
import 'package:hairbe_front/haireditor/provider/crop_image_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_wait_rank_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_woman_state_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;

final womenEditorProvider = AsyncNotifierProvider<WomenEditorNotifier, List<EditorThumbnailModel>>(WomenEditorNotifier.new);

class WomenEditorNotifier extends AsyncNotifier<List<EditorThumbnailModel>> {
  @override
  Future<List<EditorThumbnailModel>> build() async {
      final HairEditorRepositoryImpl editorRepository = ref.read(hairEditorRepositoryImplProvider);
      final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);
      String language = appInfoRepositoryImpl.deviceLnCode.toUpperCase();
      List<EditorThumbnailModel> thumbnailImages = await editorRepository.getHairStyleThumbnailList('WOMAN', language);
      thumbnailImages = thumbnailImages.where((image) => image.active).toList();

      return thumbnailImages;
  }

  Future<int> generateImage(int index) async {
    if (state is AsyncLoading || state is AsyncError) return -1;
    final HairEditorRepositoryImpl editorRepository = ref.read(hairEditorRepositoryImplProvider);

    try {
      ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
      String? croppedImagePath = ref.read(cropImageFilePathProvider);
      if (croppedImagePath == null) return -1;
      img.Image? image = await img.decodeImageFile(croppedImagePath);
      if (image == null) return -1;
      Uint8List rawData = img.encodePng(image);

      final tempDir = ref.read(tempDirProvider).requireValue;
      String imgPath = '${tempDir.path}/$EDITOR_IMAGE_DIR_NAME';
      String now = DateTime.now().year.toString() + DateTime.now().month.toString() + DateTime.now().day.toString();
      String id = const Uuid().v4();
      String imgName = '${id}_$now';
      String originImgPath = '$imgPath/${imgName}_originImg.png';
      String beforeImgPath = '$imgPath/${imgName}_beforeImg.png';

      if (!Directory(imgPath).existsSync()) await Directory(imgPath).create();
      await File(originImgPath).create();
      await File(originImgPath).writeAsBytes(rawData);
      await File(beforeImgPath).create();
      await File(beforeImgPath).writeAsBytes(rawData);

      // s3 이미지 저장요청
      HairEditorUploadUrlModel hairEditorUploadUrlModel =
          await ref.read(hairEditorRepositoryImplProvider).getOriginalImageUploadUrl(imgName, 'WOMAN');
      String preSignedUrl = hairEditorUploadUrlModel.presignedUrl;
      await ref.read(hairEditorRepositoryImplProvider).uploadImageToServer(preSignedUrl, File(originImgPath));

      // image 생성 요청 준비
      ref.read(hairEditorWomanStateProvider.notifier).update((ws) => ws.copyWith(imgName: imgName, thumbnailName: state.value![index].thumbnailName));
      HairEditorWomanRequestModel hairEditorWomanRequestModel = ref.read(hairEditorWomanStateProvider);

      // image 생성 요청 보내기
      final waitRank = await ref.read(hairEditorRepositoryImplProvider).requestSingleWomanHair(hairEditorWomanRequestModel);
      ref.read(hairEditorWaitRankProvider.notifier).update((state) => (waitRank+1)*WOMAN_EDITOR_TIME);

      // 과거의 잔재 처리
      // ref.read(hairEditorIdProvider.notifier).update((state) => imgName);
      DateTime time = DateTime.now();
      int estimatedTime = (waitRank + 1) * WOMAN_EDITOR_TIME;
      DateTime estimatedCompleteTime = time.add(Duration(seconds: estimatedTime));
      await editorRepository.setEditorImageLocalValues(
        name: imgName,
        part: WOMAN_EDITOR,
        update: false,
        time: estimatedCompleteTime.toString(),
      );

      return waitRank;
    } catch (e) {
      return -1;
    }
  }

  Future<void> fetchData() async {
    state = const AsyncValue.loading();
    try {
      final HairEditorRepositoryImpl editorRepository = ref.read(hairEditorRepositoryImplProvider);
      final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);
      String language = appInfoRepositoryImpl.deviceLnCode.toUpperCase();
      List<EditorThumbnailModel> thumbnailImages = await editorRepository.getHairStyleThumbnailList('WOMAN', language);
      thumbnailImages = thumbnailImages.where((image) => image.active).toList();

      state = AsyncValue.data(thumbnailImages);
    } catch (e) {
      state = AsyncValue.error(Exception('Fail to fetch new Data'), StackTrace.current);
    }
  }
}
