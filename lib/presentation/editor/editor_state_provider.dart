import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hairbe_front/datasource/datasource/payment_remote_datasource.dart';
import 'package:hairbe_front/datasource/repository/payment_repository_impl.dart';
import 'package:hairbe_front/domain/model/editor_request_image_create_model.dart';
import 'package:hairbe_front/domain/repository/payment_repository.dart';
import 'package:hairbe_front/presentation/editor/editor_state.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';
import 'package:hairbe_front/presentation/editor/service/editor_service.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:image/image.dart' as img;

import '../../datasource/repository/editor_repository_impl.dart';
import '../../domain/repository/editor_repository.dart';
import 'editor_result_provider.dart';

final editorStateProvider = NotifierProvider<EditorStateNotifier, EditorState>(EditorStateNotifier.new);

class EditorStateNotifier extends Notifier<EditorState> {
  @override
  EditorState build() {
    return EditorState(
      gender: Gender.women,
      originImageName: '',
      freeGeneration: false,
      selectedThumbnailName: [],
      selectedThumbnailUrl: [],
      imageSize: const Size(0, 0),
    );
  }

  String? getOriginalImagePath() {
    if (state.originImageName != '') {
      return ref.read(editorRepositoryProvider).getOriginalImagePath(state.originImageName);
    } else {
      return null;
    }
  }

  void setGender(Gender gender) {
    state = state.copyWith(gender: gender);
  }

  void setFreeGeneration(bool free) {
    state = state.copyWith(freeGeneration: free);
  }

  void setImageSize(Size imageSize) {
    state = state.copyWith(imageSize: imageSize);
  }

  Future<int> setOriginImage(File file, Size imageSize) async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);

    /// 이미지 사람 수 확인
    final options = FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
    );
    final faceDetector = FaceDetector(options: options);
    List<Face> faces = await faceDetector.processImage(
      InputImage.fromFile(file),
    );
    if (faces.isEmpty) {
      return 0;
    } else if (faces.length > 1) {
      return faces.length;
    }

    /// 이미지 압축
    final Uint8List originImgRawData = file.readAsBytesSync();
    Uint8List compressImgRawData = originImgRawData;
    const int compressSize = 1024;
    double imgWidth = imageSize.width;
    double imgHeight = imageSize.height;
    if (imgWidth > imgHeight) {
      if (imgWidth > compressSize) {
        compressImgRawData = await FlutterImageCompress.compressWithList(
          originImgRawData,
          minWidth: compressSize,
          minHeight: ((compressSize / imgWidth) * imgHeight).toInt(),
          format: CompressFormat.jpeg,
        );
        imgWidth = compressSize.toDouble();
        imgHeight = ((compressSize / imgWidth) * imgHeight).toInt().toDouble();
      } else {
        img.Image? image = img.decodeImage(originImgRawData);
        if (image == null) return 0;
        compressImgRawData = img.encodeJpg(image);
      }
    } else {
      if (imgHeight > compressSize) {
        compressImgRawData = await FlutterImageCompress.compressWithList(
          originImgRawData,
          minWidth: ((compressSize / imgHeight) * imgWidth).toInt(),
          minHeight: compressSize,
          format: CompressFormat.jpeg,
        );
        imgWidth = ((compressSize / imgHeight) * imgWidth).toInt().toDouble();
        imgHeight = compressSize.toDouble();
      } else {
        img.Image? image = img.decodeImage(originImgRawData);
        if (image == null) return 0;
        compressImgRawData = img.encodeJpg(image);
      }
    }

    /// 이미지 유효 검사
    final String imgName = await editorRepository.saveOriginalImageToLocal(compressImgRawData);
    final String imagePath = editorRepository.getOriginalImagePath(imgName);

    final String result = await editorRepository.validateImage(File(imagePath));
    if (result != 'Ok') return 0;

    state = state.copyWith(originImageName: imgName, imageSize: Size(imgWidth, imgHeight));
    return 1;
  }

  void setSelectedThumbnail({
    required List<String> thumbnailNames,
    required List<String> thumbnailUrls,
  }) {
    state = state.copyWith(
      selectedThumbnailName: thumbnailNames,
      selectedThumbnailUrl: thumbnailUrls,
    );
  }

  Future<void> requestGenerateFreeImage() async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);

    final List<String> freeStyles = editorRepository.getFreeHairStyles();
    state = state.copyWith(selectedThumbnailName: freeStyles);

    String? userUuid = userRepositoryImpl.getLocalUserUuid();
    String? token = userRepositoryImpl.getLocalUserToken();
    String imgPath = editorRepository.getOriginalImagePath(state.originImageName);
    if (userUuid == null || token == null) throw Exception("유저 정보에 오류가 있습니다.");

    try {
      // 유저 이미지 s3서버 업로드
      final String uploadImageUrl = await editorRepository.getOriginalImageUploadUrl(state.gender.genderEn, state.originImageName);
      await editorRepository.uploadImageToRemoteStorage(File(imgPath), uploadImageUrl);

      // 이미지 생성 요청 전송
      final int waitRank = await editorRepository.requestCreateWomanHairImage(EditorRequestImageCreateModel.createModelFromState(userUuid, token, state));
      ref.read(editorResultProvider.notifier).fetchDataWhenRequestImage(state.originImageName, state.imageSize, waitRank);
    } catch (e) {
      throw Exception("이미지 생성 요청 중\n서버에 문제가 생겼습니다.");
    }
  }

  Future<void> requestGeneratePaidImage() async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
    final PaymentRepository paymentRepository = ref.read(paymentRepositoryProvider);
    final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);
    String? userUuid = userRepositoryImpl.getLocalUserUuid();
    String? token = userRepositoryImpl.getLocalUserToken();
    String imgPath = editorRepository.getOriginalImagePath(state.originImageName);
    if (userUuid == null || token == null) throw Exception("유저 정보에 오류가 있습니다.");

    // 결제 진행
    try{
      await paymentRepository.purchaseAiHairShop();
    } on PaymentException catch(e){
      if (e.message != PaymentException.rejectFromUser) throw Exception(e.message);
    }

    try {
      // 유저 이미지 s3서버 업로드
      final String uploadImageUrl = await editorRepository.getOriginalImageUploadUrl(state.gender.genderEn, state.originImageName);
      await editorRepository.uploadImageToRemoteStorage(File(imgPath), uploadImageUrl);
      // 이미지 생성 요청 전송
      final int waitRank = await editorRepository.requestCreateWomanHairImage(EditorRequestImageCreateModel.createModelFromState(userUuid, token, state));
      ref.read(editorResultProvider.notifier).fetchDataWhenRequestImage(state.originImageName, state.imageSize, waitRank);
    } catch (e) {
      throw Exception("이미지 생성 요청 중\n서버에 문제가 생겼습니다.");
    }
  }
}
