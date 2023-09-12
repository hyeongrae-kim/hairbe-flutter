import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/dio/dio.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/secure_storage/secure_storage.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_files_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_model.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_s3_repository.dart';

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

  getResultImg() async {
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
      if(!(uploadResOrigin.statusCode==200 && uploadResCanny.statusCode==200 && uploadResMask.statusCode==200)){
        return;
      }
      // final respList = await Future.wait([
      //   s3Repository.putImgToS3(
      //     s3Url: originUrl,
      //     file: hairEditorRequestFiles!.originalImg,
      //   ),
      //   s3Repository.putImgToS3(
      //     s3Url: maskUrl,
      //     file: hairEditorRequestFiles!.maskImg,
      //   ),
      //   s3Repository.putImgToS3(
      //     s3Url: cannyUrl,
      //     file: hairEditorRequestFiles!.cannyImg,
      //   ),
      // ]);
      // if (!(respList[0].response.statusCode == 200 && respList[1].response.statusCode == 200 && respList[2].response.statusCode == 200)) {
      //   /// Todo server save img error
      //   return;
      // }

      /// 앞머리 합성 요청
      String? userName = await storage.read(key: 'name');
      if (userName == null) {
        state = ModelError(message: '유저 정보 상태에 문제가 생겼어요.');
        return;
      }
      String? token = await FirebaseMessaging.instance.getToken();
      if (token == null) {
        state = ModelError(message: '알림을 받을 수 없는 상태에요.');
        return;
      }
      HairEditorRequestModel hairEditorRequest = HairEditorRequestModel(
        imgName: hairEditorId!,
        userName: userName,
        token: token,
      );
      final hairEditorResp = await repository.requestBangImgGeneration(hairEditorRequest: hairEditorRequest);
      state = hairEditorResp;
    } catch (e) {
      state = ModelError(message: '이미지 생성에 실패했어요');
    }
  }
}
