import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_files_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_model.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_s3_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/hair_editor_upload_url_model.dart';

final hairEditorRequestFilesProvider = StateProvider<HairEditorRequestFilesModel?>((ref) => null);

final hairEditorProvider = StateNotifierProvider((ref) {
  final repository = ref.watch(hairEditorRepositoryProvider);
  final s3Repository = ref.watch(hairEditorS3RepositoryProvider);
  final hairEditorRequestFiles = ref.watch(hairEditorRequestFilesProvider);
  final hairEditorId = ref.watch(hairEditorIdProvider);
  final storage = ref.watch(secureStorageProvider);
  final dio = ref.watch(dioProvider);
  final notifier = HairEditorStateNotifier(
    repository: repository,
    s3Repository: s3Repository,
    hairEditorRequestFiles: hairEditorRequestFiles,
    hairEditorId: hairEditorId,
    storage: storage,
    dio: dio,
  );

  return notifier;
});

class HairEditorStateNotifier extends StateNotifier<ModelBase> {
  final HairEditorRepository repository;
  final HairEditorS3Repository s3Repository;
  final HairEditorRequestFilesModel? hairEditorRequestFiles;
  final String? hairEditorId;
  final FlutterSecureStorage storage;
  final Dio dio;

  HairEditorStateNotifier({
    required this.repository,
    required this.s3Repository,
    required this.hairEditorRequestFiles,
    required this.hairEditorId,
    required this.storage,
    required this.dio,
  }) : super(ModelLoading());

  getEditorWaitingRank() async {
    try {
      state = ModelLoading();
      if (hairEditorRequestFiles == null || hairEditorId == null) {
        state = ModelError(message: '이미지 생성에 실패했어요');
        return;
      }

      /// s3 upload url 주소 불러오기
      final resp = await repository.getImgUploadAuthorization(imgName: hairEditorId!, part: 'BANG');
      if (resp.data == null || resp.error != null) {
        state = ModelError(message: '이미지 생성에 실패했어요');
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
        /// Todo server error 처리
        print('s3 url error');
        return;
      }

      /// s3에 image 업로드
      Response uploadResOrigin = await dio.put(
        originUrl,
        data: hairEditorRequestFiles!.originalImg.readAsBytesSync(),
        options: Options(
          contentType: "image/png",
          headers: {
            "Content-Length": hairEditorRequestFiles!.originalImg.readAsBytesSync().length,
          },
        ),
      );
      Response uploadResCanny = await dio.put(
        cannyUrl,
        data: hairEditorRequestFiles!.cannyImg.readAsBytesSync(),
        options: Options(
          contentType: "image/png",
          headers: {
            "Content-Length": hairEditorRequestFiles!.cannyImg.readAsBytesSync().length,
          },
        ),
      );
      Response uploadResMask = await dio.put(
        maskUrl,
        data: hairEditorRequestFiles!.maskImg.readAsBytesSync(),
        options: Options(
          contentType: "image/png",
          headers: {
            "Content-Length": hairEditorRequestFiles!.maskImg.readAsBytesSync().length,
          },
        ),
      );
      if (!(uploadResOrigin.statusCode == 200 && uploadResCanny.statusCode == 200 && uploadResMask.statusCode == 200)) {
        state = ModelError(message: '서버에 이미지 업로드 중 문제가 생겼어요.');
        return;
      }

      /// 앞머리 합성 요청
      String? userName = await storage.read(key: 'name');
      if (userName == null) {
        state = ModelError(message: '유저 정보 상태에 문제가 생겼어요.');
        return;
      }
      String? token = await FirebaseMessaging.instance.getToken();
      if (token == null) {
        state = ModelError(message: 'FCM 에러가 발생했어요.');
        return;
      }
      HairEditorRequestModel hairEditorRequest = HairEditorRequestModel(
        imgName: hairEditorId!,
        userName: userName,
        token: token,
      );
      final hairEditorResp = await repository.requestBangImgGeneration(hairEditorRequest: hairEditorRequest);
      if (!hairEditorResp.success) {
        state = ModelError(message: '이미지 생성에 실패했어요');
      } else {
        state = hairEditorResp;
      }
    } catch (e) {
      state = ModelError(message: '이미지 생성에 실패했어요');
    }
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
