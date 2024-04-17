import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/haireditor/datasource/hair_editor_remote_data_source.dart';
import 'package:hairbe_front/haireditor/datasource/hair_editor_image_remote_data_source.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_files_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_model.dart';
import 'package:hairbe_front/haireditor/provider/crop_image_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_wait_rank_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_edit_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;

import '../../common/const/default_values.dart';
import '../model/hair_editor_upload_url_model.dart';
import '../model/image_edit_model.dart';
import '../utills/convert_ai_images.dart';
import 'hair_editor_state_provider.dart';

final hairEditorRequestFilesProvider = StateProvider<HairEditorRequestFilesModel?>((ref) => null);

final hairEditorProvider = StateNotifierProvider((ref) {
  final hairEditorRepositoryImpl = ref.watch(hairEditorRepositoryImplProvider);
  final userRepositoryImpl = ref.watch(userRepositoryImplProvider);
  final service = ref.watch(hairEditorRemoteDataSourceProvider);
  final s3Service = ref.watch(hairEditorImageRemoteDataSourceProvider);
  final imageEditorValues = ref.watch(imageEditProvider);
  final gender = ref.watch(hairEditorGenderProvider);
  final dio = ref.watch(dioProvider);
  final notifier = HairEditorStateNotifier(
    remoteDataSource: service,
    imageRemoteDataSource: s3Service,
    hairEditorRepositoryImpl: hairEditorRepositoryImpl,
    userRepositoryImpl: userRepositoryImpl,
    imageEditorValues: imageEditorValues,
    gender: gender,
    dio: dio,
    ref: ref,
  );

  return notifier;
});

class HairEditorStateNotifier extends StateNotifier<ModelBase> {
  final HairEditorRemoteDataSource remoteDataSource;
  final HairEditorImageRemoteDataSource imageRemoteDataSource;
  final HairEditorRepositoryImpl hairEditorRepositoryImpl;
  final UserRepositoryImpl userRepositoryImpl;
  final ImageEditModel? imageEditorValues;
  final Gender gender;
  final Dio dio;
  final Ref ref;

  HairEditorStateNotifier({
    required this.remoteDataSource,
    required this.imageRemoteDataSource,
    required this.hairEditorRepositoryImpl,
    required this.userRepositoryImpl,
    required this.imageEditorValues,
    required this.gender,
    required this.dio,
    required this.ref,
  }) : super(ModelLoading());

  static void computeImage(List<Object> message) {
    final String bangImgPath = message[0] as String;
    final String originImgPath = message[1] as String;
    final String cannyImgPath = message[2] as String;
    final String maskImgPath = message[3] as String;
    final double imgViewSize = message[4] as double;
    final double bangImgAngle = message[5] as double;
    final double bangImgWidth = message[6] as double;
    final double bangImgHeight = message[7] as double;
    final double bangImgOriginWidth = message[8] as double;
    final double bangImgOriginHeight = message[9] as double;
    final double bangImgPositionX = message[10] as double;
    final double bangImgPositionY = message[11] as double;
    final List<List<(int, int)>> eyes = message[12] as List<List<(int, int)>>;
    final SendPort sendPort = message[13] as SendPort;

    // final Stopwatch stopwatch = Stopwatch()..start();

    final File selectedImgFile = File(bangImgPath);
    final Uint8List bangImgBytes = selectedImgFile.readAsBytesSync();
    final Uint8List userImgBytes = File(originImgPath).readAsBytesSync();

    Uint8List originalImgRawData;
    Uint8List cannyImgRawData;
    Uint8List maskImgRawData;

    img.Image? bangImageMemory = img.decodeImage(bangImgBytes);
    img.Image? userImageMemory = img.decodeImage(userImgBytes);
    if (bangImageMemory == null || userImageMemory == null) {
      sendPort.send(false);
      return;
    }
    // print('이미지 디코딩: ${stopwatch.elapsed}');

    (originalImgRawData, cannyImgRawData, maskImgRawData) = convertAiImages(
      bangImageMemory: bangImageMemory,
      userImageMemory: userImageMemory,
      originUserImgWidth: userImageMemory.width,
      originUserImgHeight: userImageMemory.height,
      screenW: imgViewSize,
      bangImgAngle: bangImgAngle,
      bangImgWidth: bangImgWidth,
      bangImgHeight: bangImgHeight,
      bangImgOriginWidth: bangImgOriginWidth,
      bangImgOriginHeight: bangImgOriginHeight,
      bangImgPosition: Offset(bangImgPositionX, bangImgPositionY),
      eyes: eyes,
    );
    // print('이미지 제작하기: ${stopwatch.elapsed}');

    File(cannyImgPath).writeAsBytesSync(cannyImgRawData, flush: true);
    File(maskImgPath).writeAsBytesSync(maskImgRawData, flush: true);

    // print('이미지 저장: ${stopwatch.elapsed}');
    sendPort.send(true);
  }

  Future<void> processImage() async {
    final String errorMsg = Intl.message('errorMsgImageProcess');
    try {
      state = ModelLoading();
      if (imageEditorValues == null) {
        state = ModelError(message: errorMsg);
        return;
      }

      /// Editor 상태 이미지 처리중으로 변경
      ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);

      /// Isolate 완료 알려줄 Completer
      final completer = Completer<void>();

      /// 생성할 이미지 저장 파일 세팅
      final tempDir = ref.read(tempDirProvider).requireValue;
      String imgPath = '${tempDir.path}/$EDITOR_IMAGE_DIR_NAME';
      String now = DateTime.now().year.toString() + DateTime.now().month.toString() + DateTime.now().day.toString();
      String id = const Uuid().v4();
      String imgName = '${id}_$now';
      String originImgPath = '$imgPath/${imgName}_originImg.png';
      String cannyImgPath = '$imgPath/${imgName}_cannyImg.png';
      String maskImgPath = '$imgPath/${imgName}_maskImg.png';

      ref.read(hairEditorRequestFilesProvider.notifier).update(
            (state) => HairEditorRequestFilesModel(
              originalImg: File(originImgPath),
              cannyImg: File(cannyImgPath),
              maskImg: File(maskImgPath),
            ),
          );

      ref.read(hairEditorIdProvider.notifier).update((state) => imgName);

      if (!Directory(imgPath).existsSync()) {
        await Directory(imgPath).create();
        await Directory(imgPath).create();
      }
      await File(originImgPath).create();
      await File(originImgPath).writeAsBytes(imageEditorValues!.userImgCompressData, flush: true);
      await File(cannyImgPath).create();
      await File(maskImgPath).create();

      /// isolate 전달하기 위해 eye 변수타입 변경
      List<List<(int, int)>> eyesList = [];
      for (final eye in imageEditorValues!.eyesList) {
        List<(int, int)> tmp = [];
        for (final e in eye) {
          tmp.add((e.xi * IMG_RESIZE_SIZE ~/ imageEditorValues!.imgOriginWidth, e.yi * IMG_RESIZE_SIZE ~/ imageEditorValues!.imgOriginWidth));
        }
        eyesList.add(tmp);
      }

      /// 이미지 처리 isolate 전달 위해 포트 생성
      final receivePort = ReceivePort();
      Isolate? isolate;
      receivePort.listen((message) async {
        if (message == true) {
          // final Stopwatch stopwatch = Stopwatch()..start();
          // print('대기열 받기 시작 ${stopwatch.elapsed}');
          await getEditorWaitingRank(
            imgName: id,
            imgPath: imgPath,
            originalImg: File(originImgPath),
            cannyImg: File(cannyImgPath),
            maskImg: File(maskImgPath),
          );
          // print('대기열 받기 종료 ${stopwatch.elapsed}');
          completer.complete();
          receivePort.close();
          isolate?.kill();
        } else {
          state = ModelError(message: errorMsg);
        }
      });

      /// 이미지 처리
      List<Object> message = [
        imageEditorValues!.bangImgPath,
        originImgPath,
        cannyImgPath,
        maskImgPath,
        imageEditorValues!.imgViewSize,
        imageEditorValues!.hairImgAngle,
        imageEditorValues!.hairImgWidth,
        imageEditorValues!.hairImgHeight,
        imageEditorValues!.hairImgOriginWidth,
        imageEditorValues!.hairImgOriginHeight,
        imageEditorValues!.hairImgPositionDx,
        imageEditorValues!.hairImgPositionDy,
        eyesList,
        receivePort.sendPort,
      ];
      isolate = await Isolate.spawn(computeImage, message);
      await completer.future;
    } catch (e) {
      state = ModelError(message: errorMsg);
    }
  }

  Future<int?> requestBaldHair() async {
    final String errorMsg = Intl.message('errorMsgImageProcess');
    try {
      // state = ModelLoading();

      final tempDir = ref.read(tempDirProvider).requireValue;
      final String? userImagePath = ref.read(cropImageFilePathProvider);
      if (userImagePath == null) {
        // state = ModelError(message: errorMsg);
        return null;
      }
      String imgPath = '${tempDir.path}/EditorBaldImages';
      Uint8List? cropImgRawData = File(userImagePath).readAsBytesSync();

      // cropImgRawData = await ImageResize.resizeImage(cropImgRawData, 512, 512);

      if (!Directory(imgPath).existsSync()) {
        await Directory(imgPath).create();
      }
      final String now = DateTime.now().year.toString() + DateTime.now().month.toString() + DateTime.now().day.toString();
      final String id = const Uuid().v4();
      final String imgName = '${id}_$now';
      final String baldImgPath = '$imgPath/${imgName}_baldImgBefore.png';
      await File(baldImgPath).writeAsBytes(cropImgRawData);

      final resp = await remoteDataSource.getSingleImgUploadAuthorization(imgName: id, part: BALD_EDITOR);
      if (resp.data == null || resp.error != null) {
        // state = ModelError(message: errorMsg);
        return null;
      }

      final String uploadUrl = resp.data!.presignedUrl;
      await hairEditorRepositoryImpl.uploadImageToServer(uploadUrl, File(baldImgPath));

      int? rank = await getBaldEditorWaitRank(id: id, isBald: true);
      return rank;
    } catch (e) {
      // state = ModelError(message: errorMsg);
      return null;
    }
  }

  Future<int?> getBaldEditorWaitRank({
    required String id,
    bool? isBald,
  }) async {
    final String errorMsg = Intl.message('errorMsgImageProcess');
    try {
      final String? partsType = ref.read(hairEditorPartTypeProvider);
      SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
      await pref.reload();
      String? userName = pref.getString(USER_NAME_KEY);
      String? token = await FirebaseMessaging.instance.getToken();
      if (userName == null || token == null || partsType == null) {
        // state = ModelError(message: errorMsg);
        return null;
      }

      HairEditorRequestModel hairEditorRequest = HairEditorRequestModel(
        imgName: id,
        userName: userName,
        token: token,
        gender: gender.name.toUpperCase(),
      );
      Model<int?> resp;
      if (isBald == true) {
        resp = await remoteDataSource.requestBaldImgGeneration(hairEditorRequest: hairEditorRequest);
      } else if (partsType == BANG_EDITOR) {
        resp = await remoteDataSource.requestBangImgGeneration(hairEditorRequest: hairEditorRequest);
      } else {
        // state = ModelError(message: errorMsg);
        return null;
      }

      if (!resp.success || resp.data == null) {
        // state = ModelError(message: errorMsg);
        return null;
      } else {
        ref.read(hairEditorWaitRankProvider.notifier).update((state) => resp.data!);
        state = resp;
        return resp.data;
      }
    } catch (e) {
      // state = ModelError(message: errorMsg);
      return null;
    }
  }

  Future<void> getEditorWaitingRank({
    required String imgName,
    required String imgPath,
    required File originalImg,
    required File cannyImg,
    required File maskImg,
  }) async {
    const String errorMsg = '이미지 생성에 실패했습니다.';
    try {
      final String? parts = ref.read(hairEditorPartTypeProvider);
      if (parts == null) {
        state = ModelError(message: errorMsg);
        return;
      }

      /// s3 upload url 주소 불러오기
      final List<HairEditorUploadUrlModel> urls = await hairEditorRepositoryImpl.getImgUploadUrls(imgName, parts);
      String? originUrl;
      String? cannyUrl;
      String? maskUrl;
      for (final url in urls) {
        if (url.objectKey == 'ori') {
          originUrl = url.presignedUrl;
        } else if (url.objectKey == 'mask') {
          maskUrl = url.presignedUrl;
        } else if (url.objectKey == 'canny') {
          cannyUrl = url.presignedUrl;
        }
      }
      if (originUrl == null || cannyUrl == null || maskUrl == null) {
        state = ModelError(message: errorMsg);
        return;
      }

      /// s3에 image 업로드
      await Future.wait([
        hairEditorRepositoryImpl.uploadImageToServer(originUrl, parts == MEN_EDITOR ? cannyImg : originalImg),
        hairEditorRepositoryImpl.uploadImageToServer(cannyUrl, cannyImg),
        hairEditorRepositoryImpl.uploadImageToServer(maskUrl, maskImg),
      ]);

      /// 머리 합성 요청
      String? userName = userRepositoryImpl.getLocalUserUuid();
      String? token = userRepositoryImpl.getLocalUserToken();
      if (userName == null || token == null) {
        state = ModelError(message: errorMsg);
        return;
      }
      HairEditorRequestModel hairEditorRequest = HairEditorRequestModel(
        imgName: imgName,
        userName: userName,
        token: token,
        gender: gender.name.toUpperCase(),
      );

      Model<int?> rankResp;
      if (parts == BANG_EDITOR) {
        final hairEditorResp = await remoteDataSource.requestBangImgGeneration(hairEditorRequest: hairEditorRequest);
        if (!hairEditorResp.success || hairEditorResp.data == null) {
          state = ModelError(message: errorMsg);
          return;
        }
        rankResp = hairEditorResp;
      } else if (parts == MEN_EDITOR) {
        final hairEditorResp = await remoteDataSource.requestFullHairImgGeneration(hairEditorRequest: hairEditorRequest);
        if (!hairEditorResp.success || hairEditorResp.data == null) {
          state = ModelError(message: errorMsg);
          return;
        }
        rankResp = hairEditorResp;
      } else {
        /// parts error
        state = ModelError(message: errorMsg);
        return;
      }
      ref.read(hairEditorWaitRankProvider.notifier).update((state) => rankResp.data!);

      DateTime now = DateTime.now();
      int estimatedTime = (rankResp.data! + 1) * EDITOR_TIME;
      DateTime estimatedCompleteTime = now.add(Duration(seconds: estimatedTime));
      await hairEditorRepositoryImpl.setEditorImageLocalValues(
        name: imgName,
        part: parts,
        update: false,
        time: estimatedCompleteTime.toString(),
      );
      state = rankResp;
    } catch (e) {
      state = ModelError(message: errorMsg);
    }
  }

  Future<void> checkEditorState() async {
    try{
      String? imgName = hairEditorRepositoryImpl.getEditorImageName();
      String? part = hairEditorRepositoryImpl.getEditorImagePartType();
      bool? updated = hairEditorRepositoryImpl.getEditorImageUpdate();
      String? completeTimeString = hairEditorRepositoryImpl.getEditorImageCompletionTime();

      if(imgName==null || part==null || updated==null || completeTimeString==null) return;

      DateTime currentTime = DateTime.now();
      DateTime completeTime = DateTime.parse(completeTimeString);
      if(updated){  // Editor 생성 중 화면에서 벗어났지만, FCM을 통해 정상적으로 데이터 받음.
        ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
      } else{   // Editor 생성 중 앱을 종료하였으며, 상태 점검
        if(currentTime.isAfter(completeTime)){  // case) 시간이 지나서 만료됨. 초기화 하기.
          await hairEditorRepositoryImpl.removeEditorImageLocalValues();
          ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
          return;
        } else{  // 만료되지 않았을 땐 서버에 완성된 이미지 있는지 검사
          bool hasCompleteImg = await hairEditorRepositoryImpl.hasCompleteImg(imgName, part);
          if(hasCompleteImg){  // case) 완성된 이미지 존재. 받지 않음.
            String url = await hairEditorRepositoryImpl.getResultImgUrlFromServer(imgName, part);
            Uint8List imageData = await hairEditorRepositoryImpl.downloadImageFromServer(url);
            await hairEditorRepositoryImpl.saveDataToLocalAppDir('ResultImages', 'resultImg.png', imageData);
            await hairEditorRepositoryImpl.setEditorImageUpdate(true);
            ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
          } else{  // case) 아직 제작 중
            ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.loading);
          }
        }
      }
    } catch(e) {
      throw Exception("Fail to check editor state");
    }
  }

  // Future<bool?> getResultImgTF({
  //   required String imgName,
  //   required String part,
  // }) async {
  //   try {
  //     final resp = await remoteDataSource.getResultImgExist(
  //       imgName: imgName,
  //       part: part,
  //     );
  //     if (!resp.success || resp.data == null) {
  //       return null;
  //     }
  //     return resp.data;
  //   } catch (e) {
  //     return null;
  //   }
  // }
  //
  // Future<bool> saveResultImgFromServer(String imgName, String part) async {
  //   const String errorMsg = '';
  //   try {
  //     final resp = await remoteDataSource.getResultImg(imgName: imgName, part: part);
  //     if (!resp.success || resp.data == null) {
  //       return false;
  //     }
  //     final Directory dir = await getApplicationDocumentsDirectory();
  //     String dirPath = '${dir.path}/ResultImages';
  //     String imgPath = '${dir.path}/ResultImages/resultImg.png';
  //     bool saveImg = await downloadAndSaveImg(
  //       imgUrl: resp.data!,
  //       dirPath: dirPath,
  //       imgPath: imgPath,
  //       isResult: true,
  //     );
  //
  //     return saveImg;
  //   } catch (e) {
  //     return false;
  //   }
  // }
}
