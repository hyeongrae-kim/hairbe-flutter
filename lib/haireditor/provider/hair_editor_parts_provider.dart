import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/haireditor/datasource/hair_editor_remote_data_source.dart';
import 'package:hairbe_front/haireditor/datasource/hair_editor_image_remote_data_source.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_images_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_parts_list_model.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/dio/dio.dart';
import '../../common/model/base_model.dart';

final hairEditorPartsProvider = StateNotifierProvider((ref) {
  final remoteDataSource = ref.watch(hairEditorRemoteDataSourceProvider);
  final s3RemoteDataSource = ref.watch(hairEditorImageRemoteDataSourceProvider);
  final dio = ref.watch(dioProvider);
  final notifier = HairEditorPartsStateNotifier(
    remoteDataSource: remoteDataSource,
    s3RemoteDataSource: s3RemoteDataSource,
    dio: dio,
    ref: ref,
  );

  return notifier;
});

class HairEditorPartsStateNotifier extends StateNotifier<ModelBase> {
  final HairEditorRemoteDataSource remoteDataSource;
  final HairEditorImageRemoteDataSource s3RemoteDataSource;
  final Dio dio;
  final Ref ref;

  HairEditorPartsStateNotifier({
    required this.remoteDataSource,
    required this.s3RemoteDataSource,
    required this.dio,
    required this.ref,
  }) : super(ModelLoading());

  getHairParts() async {
    final String errorMsg = Intl.message('errorMsgEditorServer');
    state = ModelLoading();

    String? partsType = ref.read(hairEditorPartTypeProvider);
    if (partsType == null) {
      state = ModelError(message: errorMsg);
      return;
    }
    try {
      final appDir = ref.read(appDirProvider).requireValue;
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider).requireValue;
      await prefs.reload();

      /// 서버로부터 이미지 리스트 항목 불러오기
      final imageNamesResp = await remoteDataSource.getHairEditorImagesList(part: partsType);
      if (imageNamesResp is ModelError) {
        state = ModelError(message: errorMsg);
        return;
      } else if (imageNamesResp.data == null || imageNamesResp.data!.isEmpty) {
        state = ModelError(message: errorMsg);
        return;
      }

      /// 서버와 로컬 저장 파츠 비교
      bool update = false;
      List<String>? partImgNamesLocal = prefs.getStringList('${partsType}_imgNames');
      List<String> partImgNamesServer = imageNamesResp.data!;
      if (partImgNamesLocal == null) {
        update = true;
      } else {
        update = hasUpdates(partImgNamesLocal, partImgNamesServer, '${appDir.path}/$partsType');
      }

      /// 파츠 이미지 리스트 업데이트
      if (update) {
        String filePath = '${appDir.path}/$partsType';

        /// 썸네일, 파츠 이미지 서버요청 및 정렬, 에러처리
        final String language = prefs.getString(LANGUAGE_CODE_KEY) ?? ENGLISH;
        final imageListResp = await remoteDataSource.getHairEditorImages(
          part: partsType,
          language: language.toUpperCase(),
        );
        if (imageListResp.data == null || !imageListResp.success || imageListResp.data!.isEmpty) {
          state = ModelError(message: errorMsg);
          return;
        }

        /// Bang Images 정렬
        if (partsType == BANG_EDITOR) {
          imageListResp.data = sortBangs(imageListResp.data!);
        } else if (partsType == MEN_EDITOR) {
          imageListResp.data = sortFullHair(imageListResp.data!);
        }

        /// 기존파일 삭제
        if (Directory(filePath).existsSync()) {
          if (Directory('$filePath/thumbnail').existsSync()) await Directory('$filePath/thumbnail').delete(recursive: true);
          if (Directory('$filePath/parts').existsSync()) await Directory('$filePath/parts').delete(recursive: true);
          await Directory(filePath).delete(recursive: true);
        }
        await Directory(filePath).create();

        partImgNamesLocal = [];

        /// 이미지 로컬에 저장하기
        for (final part in imageListResp.data!) {
          String imgName = part.name;
          String thumbnailServerPath = part.imgPath;
          String partServerPath = part.partPath;
          String thumbnailLocalPath = '$filePath/thumbnail';
          String partsLocalPath = '$filePath/parts';

          /// 이미지 로컬에 저장
          bool successThumbnail = await downloadAndSaveImg(
            imgUrl: thumbnailServerPath,
            dirPath: thumbnailLocalPath,
            imgPath: '$thumbnailLocalPath/$imgName',
            isResult: false,
          );
          bool successPart = await downloadAndSaveImg(
            imgUrl: partServerPath,
            dirPath: partsLocalPath,
            imgPath: '$partsLocalPath/$imgName',
            isResult: false,
          );
          if (!successThumbnail || !successPart) {
            state = ModelError(message: errorMsg);
            return;
          }

          /// 이미지 이름 업데이트
          partImgNamesLocal.add(imgName);
        }
        await prefs.setStringList('${partsType}_imgNames', partImgNamesLocal);
      }

      /// data 정리하여 전달
      List<HairEditorPartsImageModel> thumbnailImgPaths = [];
      List<HairEditorPartsImageModel> partsImgPaths = [];
      final List<String> bangType = ['ALL', Intl.message('bangTypeFull'), Intl.message('bangTypeSeeThrough'), Intl.message('bangTypeSide')];
      final List<String> menType = [
        'ALL',
        Intl.message('manTypeDandy'),
        Intl.message('manTypeDrop'),
        Intl.message('manTypeFormad'),
        Intl.message('manTypeGuile'),
        Intl.message('manTypeLeaf'),
        Intl.message('manTypeLong'),
        Intl.message('manTypeSwallowPerm'),
        Intl.message('manTypeOther'),
      ];
      for (final name in partImgNamesLocal!) {
        String category = '';
        if (partsType == BANG_EDITOR) {
          if (name.contains('choppy')) {
            continue;
          } else if (name.contains('full')) {
            category = bangType[1];
          } else if (name.contains('side')) {
            category = bangType[3];
          } else {
            category = bangType[2];
          }
        } else if (partsType == MEN_EDITOR) {
          if(name.contains('dandy')){
            category = menType[1];
          } else if(name.contains('drop')){
            category = menType[2];
          } else if(name.contains('formad')){
            category = menType[3];
          } else if(name.contains('guile')){
            category = menType[4];
          } else if(name.contains('leaf')){
            category = menType[5];
          } else if(name.contains('long')){
            category = menType[6];
          } else if(name.contains('swallow')){
            category = menType[7];
          } else {
            category = menType[8];
          }
        }
        thumbnailImgPaths.add(HairEditorPartsImageModel(
          path: '${appDir.path}/$partsType/thumbnail/$name',
          category: category,
        ));
        partsImgPaths.add(HairEditorPartsImageModel(
          path: '${appDir.path}/$partsType/parts/$name',
          category: category,
        ));
      }

      HairEditorPartsListModel hairEditorPartListModel = HairEditorPartsListModel(
        length: thumbnailImgPaths.length,
        thumbnailPaths: thumbnailImgPaths,
        partsPaths: partsImgPaths,
        category: partsType == BANG_EDITOR ? bangType : menType,
      );

      state = Model<HairEditorPartsListModel>(
        success: true,
        data: hairEditorPartListModel,
      );
    } catch (e) {
      state = ModelError(message: errorMsg);
    }
  }

  List<HairEditorImagesModel> sortBangs(List<HairEditorImagesModel> parts) {
    List<HairEditorImagesModel> partsList = [];
    for (final r in parts) {
      if (r.stickerCategory == 'BANG_FULL') {
        partsList.add(r);
      }
    }
    for (final r in parts) {
      if (r.stickerCategory == 'BANG_SEE_THROUGH') {
        partsList.add(r);
      }
    }
    for (final r in parts) {
      if (r.stickerCategory == 'BANG_CHOPPY') {
        partsList.add(r);
      }
    }
    for (final r in parts) {
      if (r.stickerCategory == 'BANG_SIDE') {
        partsList.add(r);
      }
    }

    return partsList;
  }

  List<HairEditorImagesModel> sortFullHair(List<HairEditorImagesModel> parts) {
    List<HairEditorImagesModel> dandy = [];
    List<HairEditorImagesModel> drop = [];
    List<HairEditorImagesModel> formad = [];
    List<HairEditorImagesModel> guile = [];
    List<HairEditorImagesModel> leaf = [];
    List<HairEditorImagesModel> long = [];
    List<HairEditorImagesModel> swallow = [];
    List<HairEditorImagesModel> other = [];
    for (final parts in parts) {
      switch (parts.stickerCategory) {
        case 'FULL_HAIR_DANDY':
          dandy.add(parts);
        case 'FULL_HAIR_DROP':
          drop.add(parts);
        case 'FULL_HAIR_FORMAD':
          formad.add(parts);
        case 'FULL_HAIR_GUILE':
          guile.add(parts);
        case 'FULL_HAIR_LEAF':
          leaf.add(parts);
        case 'FULL_HAIR_LONG':
          long.add(parts);
        case 'FULL_HAIR_SWALLOW_PERM':
          swallow.add(parts);
        case 'FULL_HAIR_OTHER':
          other.add(parts);
        default:
          continue;
      }
    }
    dandy.addAll(drop);
    dandy.addAll(formad);
    dandy.addAll(guile);
    dandy.addAll(leaf);
    dandy.addAll(long);
    dandy.addAll(swallow);
    dandy.addAll(other);
    return dandy;
  }

  bool hasUpdates(List<String> localList, List<String> serverList, String pathPrefix) {
    Set<String> localSet = localList.toSet();
    Set<String> serverSet = serverList.toSet();

    if (localSet.length != serverSet.length) {
      return true;
    }

    for (String item in localSet) {
      final String thumbnailPath = '$pathPrefix/thumbnail/$item';
      final String partsPath = '$pathPrefix/parts/$item';

      if (!serverSet.contains(item) || !File(thumbnailPath).existsSync() || !File(partsPath).existsSync()) {
        return true;
      }
    }

    return false;
  }
}
