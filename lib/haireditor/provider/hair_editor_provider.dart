import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_files_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_model.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_wait_rank_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_edit_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_s3_repository.dart';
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
  final repository = ref.watch(hairEditorRepositoryProvider);
  final s3Repository = ref.watch(hairEditorS3RepositoryProvider);
  final imageEditorValues = ref.watch(imageEditProvider);
  // final hairEditorRequestFiles = ref.watch(hairEditorRequestFilesProvider);
  // final hairEditorId = ref.watch(hairEditorIdProvider);
  final storage = ref.watch(secureStorageProvider);
  final dio = ref.watch(dioProvider);
  final notifier = HairEditorStateNotifier(
    repository: repository,
    s3Repository: s3Repository,
    imageEditorValues: imageEditorValues,
    storage: storage,
    dio: dio,
    ref: ref,
  );

  return notifier;
});

class HairEditorStateNotifier extends StateNotifier<ModelBase> {
  final HairEditorRepository repository;
  final HairEditorS3Repository s3Repository;
  final ImageEditModel? imageEditorValues;
  final FlutterSecureStorage storage;
  final Dio dio;
  final Ref ref;

  HairEditorStateNotifier({
    required this.repository,
    required this.s3Repository,
    required this.imageEditorValues,
    required this.storage,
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

    // /// Bang Image Rotate
    // double degree = bangImgAngle * (180 / pi);
    // img.Image bangRotateImageMemory = img.copyRotate(bangImageMemory, angle: degree);
    //
    // /// image를 rotate를 하고 나면 width, height에 오차가 발생함. 이를 해결하기 위해 만듬.
    // double ratio = userImageMemory.width / imgViewSize;
    // double bangRotateImagePosX = bangImgWidth - bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth);
    // double bangRotateImagePosY = bangImgHeight - bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight);
    // double bangRotateImageWidth = (bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth) - 4) * ratio;
    // double bangRotateImageHeight = (bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight) - 4) * ratio;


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
    const String errorMsg = '이미지 처리 중\n에러가 발생했습니다.';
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
      final tempDir = await getTemporaryDirectory();
      String imgPath = '${tempDir.path}/EditorImages';
      String now = DateTime.now().year.toString() + DateTime.now().month.toString() + DateTime.now().day.toString();
      String id = const Uuid().v4();
      String imgName = '${id}_$now';
      String originImgPath = '$imgPath/${imgName}_originImg.png';
      String cannyImgPath = '$imgPath/${imgName}_cannyImg.png';
      String maskImgPath = '$imgPath/${imgName}_maskImg.png';

      ref.read(hairEditorRequestFilesProvider.notifier).update((state) => HairEditorRequestFilesModel(
            originalImg: File(originImgPath),
            cannyImg: File(cannyImgPath),
            maskImg: File(maskImgPath),
          ));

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
          final Stopwatch stopwatch = Stopwatch()..start();
          // print('대기열 받기 시작 ${stopwatch.elapsed}');
          await getEditorWaitingRank(
            id: id,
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

  Future<void> getEditorWaitingRank({
    required String id,
    required String imgPath,
    required File originalImg,
    required File cannyImg,
    required File maskImg,
  }) async {
    const String errorMsg = '이미지 생성에 실패했습니다.';
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.reload();
      await pref.setString('image_name', id);
      await pref.setString('part', 'BANG');
      await pref.setBool('image_updated', false);

      /// s3 upload url 주소 불러오기
      final resp = await repository.getImgUploadAuthorization(imgName: id, part: 'BANG');
      if (resp.data == null || resp.error != null) {
        state = ModelError(message: errorMsg);
        return;
      }
      List<HairEditorUploadUrlModel> urls = resp.data!;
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
      final List<int?> uploadResultCodes = await Future.wait([
        uploadImageToS3(originUrl, originalImg),
        uploadImageToS3(cannyUrl, cannyImg),
        uploadImageToS3(maskUrl, maskImg),
      ]);
      for (final code in uploadResultCodes) {
        if (code == null || code != 200) {
          state = ModelError(message: errorMsg);
          return;
        }
      }

      /// 앞머리 합성 요청
      String? userName = await storage.read(key: 'name');
      String? token = await FirebaseMessaging.instance.getToken();
      if (userName == null || token == null) {
        state = ModelError(message: errorMsg);
        return;
      }

      HairEditorRequestModel hairEditorRequest = HairEditorRequestModel(
        imgName: id,
        userName: userName,
        token: token,
      );
      final hairEditorResp = await repository.requestBangImgGeneration(hairEditorRequest: hairEditorRequest);
      if (!hairEditorResp.success || hairEditorResp.data == null) {
        state = ModelError(message: errorMsg);
        return;
      } else {
        ref.read(hairEditorWaitRankProvider.notifier).update((state) => hairEditorResp.data!);
        state = hairEditorResp;
      }
    } catch (e) {
      state = ModelError(message: errorMsg);
    }
  }

  Future<int?> uploadImageToS3(String url, File image) async {
    Response uploadResMask = await dio.put(
      url,
      data: image.readAsBytesSync(),
      options: Options(
        contentType: "image/png",
        headers: {
          "Content-Length": image.readAsBytesSync().length,
        },
      ),
    );

    return uploadResMask.statusCode;
  }

  Future<bool?> getResultImgTF({
    required String imgName,
    required String part,
  }) async {
    try {
      final resp = await repository.getResultImgExist(
        imgName: imgName,
        part: part,
      );
      if (!resp.success || resp.data == null) {
        return null;
      }
      return resp.data;
    } catch (e) {
      return null;
    }
  }

  Future<bool> saveResultImgFromServer(String imgName, String part) async {
    const String errorMsg = '';
    try {
      final resp = await repository.getResultImg(imgName: imgName, part: part);
      if (!resp.success || resp.data == null) {
        return false;
      }
      final Directory dir = await getApplicationDocumentsDirectory();
      String dirPath = '${dir.path}/ResultImages';
      String imgPath = '${dir.path}/ResultImages/resultImg.png';
      bool saveImg = await downloadAndSaveImg(
        imgUrl: resp.data!,
        dirPath: dirPath,
        imgPath: imgPath,
        isResult: true,
      );

      return saveImg;
    } catch (e) {
      return false;
    }
  }
}
