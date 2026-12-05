import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hairbe_front/common/exception/base_exception.dart';
import 'package:hairbe_front/datasource/repository/payment_repository_impl.dart';
import 'package:hairbe_front/domain/model/editor_request_image_create_model.dart';
import 'package:hairbe_front/domain/repository/payment_repository.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:image/image.dart' as img;

import '../../../datasource/repository/editor_repository_impl.dart';
import '../../../domain/repository/editor_repository.dart';
import '../editor_result_provider.dart';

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

  Future<int> setOriginImage(File file, Size imageSize, bool fromRecordButton) async {
    final EditorRepository editorRepository = ref.read(editorRepositoryProvider);

    /// 이미지 사람 수 확인
    if(!fromRecordButton){
      final options = FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
      );
      final faceDetector = FaceDetector(options: options);
      List<Face> faces = await faceDetector.processImage(
        InputImage.fromFile(file),
      );
      faceDetector.close();
      if (faces.isEmpty) {
        return 0;
      } else if (faces.length > 1) {
        return faces.length;
      }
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

    if(!fromRecordButton){
      final String result = await editorRepository.validateImage(File(imagePath));
      if (result != 'Ok') return 0;
    }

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

  Future<void> setStateFromRecord(String? originImgPath, Size imgSize) async {
    if(originImgPath==null){
      state = EditorState(
        gender: Gender.women,
        originImageName: '',
        freeGeneration: false,
        selectedThumbnailName: [],
        selectedThumbnailUrl: [],
        imageSize: const Size(0, 0),
      );
    } else{
      state = EditorState(
        gender: Gender.women,
        originImageName: '',
        freeGeneration: false,
        selectedThumbnailName: [],
        selectedThumbnailUrl: [],
        imageSize: imgSize,
      );
      await setOriginImage(File(originImgPath), imgSize, true);
    }
  }

  Future<void> requestGenerateFreeImage() async {
    try {
      final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
      final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);

      final List<String> freeStyles = editorRepository.getFreeHairStyles();
      state = state.copyWith(selectedThumbnailName: freeStyles);

      String? userUuid = userRepositoryImpl.getLocalUserUuid();
      String? token = userRepositoryImpl.getLocalUserToken();
      String imgPath = editorRepository.getOriginalImagePath(state.originImageName);
      if (userUuid == null || token == null) throw BaseException(BaseException.userInfoException, '사용자 정보를 불러올 수 없습니다.');

      // 유저 이미지 s3서버 업로드
      final String uploadImageUrl = await editorRepository.getOriginalImageUploadUrl(state.gender.genderEn, state.originImageName);
      await editorRepository.uploadImageToRemoteStorage(File(imgPath), uploadImageUrl);

      // 이미지 생성 요청 전송
      final int waitRank = await editorRepository.requestCreateWomanHairImage(_createImageRequest(userUuid, token));
      ref.read(editorResultProvider.notifier).fetchDataWhenRequestImage(state.originImageName, state.imageSize, waitRank);
    } catch (e) {
      throw BaseException('이미지 생성 오류', '이미지 생성 요청 중\n오류가 발생하였습니다');
    }
  }

  Future<void> requestGeneratePaidImage() async {
    try {
      final EditorRepository editorRepository = ref.read(editorRepositoryProvider);
      final PaymentRepository paymentRepository = ref.read(paymentRepositoryProvider);
      final UserRepositoryImpl userRepositoryImpl = ref.read(userRepositoryImplProvider);

      String? userUuid = userRepositoryImpl.getLocalUserUuid();
      String? token = userRepositoryImpl.getLocalUserToken();
      String imgPath = editorRepository.getOriginalImagePath(state.originImageName);
      if (userUuid == null || token == null) throw BaseException(BaseException.userInfoException, '사용자 정보를 불러올 수 없습니다.');

      // 유저 이미지 s3서버 업로드
      final String uploadImageUrl = await editorRepository.getOriginalImageUploadUrl(state.gender.genderEn, state.originImageName);
      await editorRepository.uploadImageToRemoteStorage(File(imgPath), uploadImageUrl);

      // 결제 진행
      await paymentRepository.purchaseAiHairShop();
      // 이미지 생성 요청 전송
      try {
        final int waitRank = await editorRepository.requestCreateWomanHairImage(_createImageRequest(userUuid, token));
        ref.read(editorResultProvider.notifier).fetchDataWhenRequestImage(state.originImageName, state.imageSize, waitRank);
      } catch (e) {
        throw BaseException('서버 오류', '이미지 생성 요청 중\n서버에서 에러가 발생했습니다.');
      }
    } catch(e){
      if(e is BaseException) rethrow;
      throw BaseException('이미지 생성 오류', '이미지 생성 요청 중\n오류가 발생하였습니다');
    }
  }

  /// 현재 에디터 상태로 이미지 생성 요청 모델을 만든다.
  EditorRequestImageCreateModel _createImageRequest(String userUuid, String token) {
    return EditorRequestImageCreateModel(
      imgName: state.originImageName,
      userName: userUuid,
      token: token,
      thumbnailNameList: state.selectedThumbnailName,
      freeGeneration: state.freeGeneration,
      imageWidth: state.imageSize.width.toInt(),
      imageHeight: state.imageSize.height.toInt(),
    );
  }
}
