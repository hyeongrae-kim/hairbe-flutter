import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_images_model.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/dio/dio.dart';
import '../../common/model/base_model.dart';
import '../repository/hair_editor_repository.dart';
import '../repository/hair_editor_s3_repository.dart';

final hairEditorPartsProvider = StateNotifierProvider((ref) {
  final repository = ref.watch(hairEditorRepositoryProvider);
  final s3Repository = ref.watch(hairEditorS3RepositoryProvider);
  final dio = ref.watch(dioProvider);
  final notifier = HairEditorPartsStateNotifier(
    repository: repository,
    s3Repository: s3Repository,
    dio: dio,
  );

  return notifier;
});

class HairEditorPartsStateNotifier extends StateNotifier<ModelBase> {
  final HairEditorRepository repository;
  final HairEditorS3Repository s3Repository;
  final Dio dio;

  HairEditorPartsStateNotifier({
    required this.repository,
    required this.s3Repository,
    required this.dio,
  }) : super(ModelLoading());

  getHairParts(String partType) async {
    final String errorMsg = Intl.message('errorMsgEditorServer');
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final prefs = await SharedPreferences.getInstance();

      /// 이미지 로컬 디렉토리 파일 여부 검사
      String filePath = '${appDir.path}/$partType';
      bool init = false;
      if (!Directory(filePath).existsSync()) {
        init = true;
      }

      /// 썸네일, 파츠 이미지 서버요청 및 정렬, 에러처리
      final resp = await repository.getHairEditorImages(part: partType);
      if (resp.data == null || !resp.success || resp.data!.isEmpty) {
        state = ModelError(message: errorMsg);
        return;
      }

      /// img name 가져와서 비교하기
      List<String>? partImgNames = prefs.getStringList('${partType}_imgNames');
      bool update = partImgNames == null || (partImgNames.length != resp.data!.length);
      if (init || update) {
        /// Bang Images 정렬
        List<HairEditorImagesModel> partsList = [];
        for (final r in resp.data!) {
          if (r.stickerCategory == 'BANG_FULL') {
            partsList.add(r);
          }
        }
        for (final r in resp.data!) {
          if (r.stickerCategory == 'BANG_SEE_THROUGH') {
            partsList.add(r);
          }
        }
        for (final r in resp.data!) {
          if (r.stickerCategory == 'BANG_CHOPPY') {
            partsList.add(r);
          }
        }
        for (final r in resp.data!) {
          if (r.stickerCategory == 'BANG_SIDE') {
            partsList.add(r);
          }
        }

        if (Directory(filePath).existsSync()) {
          await Directory('$filePath/thumbnail').delete(recursive: true);
          await Directory('$filePath/parts').delete(recursive: true);
          await Directory(filePath).delete(recursive: true);
        }
        await Directory(filePath).create();

        partImgNames = [];

        /// 이미지 로컬에 저장하기
        for (final part in partsList) {
          /// 서버에서 받아온 파트 변수치환
          String imgName = part.name;
          String thumbnailS3Path = part.imgPath;
          String partS3Path = part.partPath;
          String category = part.stickerCategory;

          /// 이미지 저장공간 경로
          String thumbnailImgPath = '$filePath/thumbnail';
          String partsImgPath = '$filePath/parts';

          /// 이미지 로컬에 저장
          bool successThumbnail = await downloadAndSaveImg(
            imgUrl: thumbnailS3Path,
            dirPath: thumbnailImgPath,
            imgPath: '$thumbnailImgPath/$imgName',
            isResult: false,
          );
          bool successPart = await downloadAndSaveImg(
            imgUrl: partS3Path,
            dirPath: partsImgPath,
            imgPath: '$partsImgPath/$imgName',
            isResult: false,
          );
          if (!successThumbnail || !successPart) {
            state = ModelError(message: errorMsg);
            return;
          }
          /// 이미지 이름 업데이트
          partImgNames.add(imgName);
        }
        /// 업데이트 완료
        await prefs.setStringList('${partType}_imgNames', partImgNames);
      }
      state = resp;
    } catch (e) {
      state = ModelError(message: errorMsg);
    }
  }
}
