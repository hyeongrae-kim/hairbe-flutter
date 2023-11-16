import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_images_model.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:intl/intl.dart';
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
    ref: ref,
  );

  return notifier;
});

class HairEditorPartsStateNotifier extends StateNotifier<ModelBase> {
  final HairEditorRepository repository;
  final HairEditorS3Repository s3Repository;
  final Dio dio;
  final Ref ref;

  HairEditorPartsStateNotifier({
    required this.repository,
    required this.s3Repository,
    required this.dio,
    required this.ref,
  }) : super(ModelLoading());

  getHairParts() async {
    // final Stopwatch stopwatch = Stopwatch();
    // stopwatch.start();
    final String errorMsg = Intl.message('errorMsgEditorServer');

    String? partType = ref.read(hairEditorPartTypeProvider);
    if(partType==null){
      state = ModelError(message: errorMsg);
      return;
    }
    try {
      final appDir = await ref.read(appDirProvider);
      final SharedPreferences prefs = await ref.read(prefProvider);
      await prefs.reload();

      /// 서버로부터 이미지 리스트 항목 불러오기
      final check = await repository.getHairEditorImagesList(part: partType);
      if(check is ModelError){
        state = ModelError(message: errorMsg);
        return;
      } else if(check.data==null || check.data!.isEmpty){
        state = ModelError(message: errorMsg);
        return;
      }

      /// 서버와 로컬 저장 파츠 비교
      bool update = false;
      List<String>? partImgNamesLocal = prefs.getStringList('${partType}_imgNames');
      List<String>? partImgNamesServer = check.data;
      if(partImgNamesLocal==null || partImgNamesServer!.length != partImgNamesServer.length){
        update = true;
      } else {
        partImgNamesLocal.sort();
        partImgNamesServer.sort();
        for(int i=0; i<partImgNamesServer.length; i++){
          final String thumbnailPath = '${appDir.path}/$partType/thumbnail/${partImgNamesLocal[i]}';
          final String partsPath = '${appDir.path}/$partType/parts/${partImgNamesLocal[i]}';

          if(partImgNamesServer[i] != partImgNamesLocal[i]){
            update = true;
            break;
          } else if(!File(thumbnailPath).existsSync() || !File(partsPath).existsSync()){
            update = true;
            break;
          }
        }
      }

      /// Update parts
      // Stopwatch stopwatch = Stopwatch();
      // stopwatch.start();
      if(update){
        String filePath = '${appDir.path}/$partType';

        /// 썸네일, 파츠 이미지 서버요청 및 정렬, 에러처리
        final String language = prefs.getString(LANGUAGE_CODE_KEY) ?? ENGLISH;
        final resp = await repository.getHairEditorImages(
          part: partType,
          language: language.toUpperCase(),
        );
        if (resp.data == null || !resp.success || resp.data!.isEmpty) {
          state = ModelError(message: errorMsg);
          return;
        }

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
        resp.data = partsList;
        if (Directory(filePath).existsSync()) {
          if (Directory('$filePath/thumbnail').existsSync()) await Directory('$filePath/thumbnail').delete(recursive: true);
          if (Directory('$filePath/parts').existsSync()) await Directory('$filePath/parts').delete(recursive: true);
          await Directory(filePath).delete(recursive: true);
        }
        await Directory(filePath).create();

        partImgNamesLocal = [];

        /// 이미지 로컬에 저장하기
        // Stopwatch stopwatch = Stopwatch();
        // stopwatch.start();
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
          partImgNamesLocal.add(imgName);
        }
        // print(stopwatch.elapsed);
        // stopwatch.stop();

        /// 업데이트 완료
        await prefs.setStringList('${partType}_imgNames', partImgNamesLocal);
        check.data = partImgNamesLocal;
      }
      state = check;
      // print(stopwatch.elapsed);
      // stopwatch.stop();
    } catch (e) {
      // print(e);
      state = ModelError(message: errorMsg);
    }
  }
}
