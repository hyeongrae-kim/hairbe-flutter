import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_screen.dart';
import 'package:hairbe_front/presentation/editor/editor_state_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_style_pick_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_style_pick_screen.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

import '../../ui/dialog/hb_error_dialog.dart';
import '../../ui/dialog/hb_text_only_dialog.dart';
import '../photo_detail_screen.dart';
import '../photo_detail_screen_provider.dart';

class GridPhotoItem extends ConsumerWidget {
  final AssetEntity assetEntity;
  final int idx;
  final double gridWidth;

  const GridPhotoItem({
    required this.assetEntity,
    required this.idx,
    required this.gridWidth,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int selectPhotoState = ref.watch(selectPhotoStateProvider);
    const errorText = '사진 파일의 경로를 불러오는데\n실패하였습니다.';

    return GestureDetector(
      onTap: () async {
        if (selectPhotoState != -1) return;

        ref.read(selectPhotoStateProvider.notifier).update((state) => idx);

        File? file = await assetEntity.file;
        Size size = assetEntity.size;
        if (context.mounted) {
          if (file == null) {
            showDialog(
                context: context,
                builder: (BuildContext context) {
                  return const HbErrorDialog(errorText: errorText);
                });
            ref.read(selectPhotoStateProvider.notifier).update((state) => -1);
          } else {
            _onPhotoTap(file, size, context, ref);
          }
        }
      },
      child: Padding(
        padding: idx % 3 == 0
            ? const EdgeInsets.only(
                left: 1.0,
                bottom: 2.0,
              )
            : (idx - 1) % 3 == 0
                ? const EdgeInsets.only(
                    right: 1.0,
                    bottom: 2.0,
                  )
                : const EdgeInsets.only(
                    right: 1.0,
                    left: 1.0,
                    bottom: 2.0,
                  ),
        child: Stack(
          children: [
            AssetEntityImage(
              assetEntity,
              isOriginal: false,
              width: gridWidth,
              height: gridWidth,
              fit: BoxFit.cover,
            ),
            Positioned(
              bottom: 0.0,
              right: 0.0,
              child: GestureDetector(
                onTap: () async {
                  ref.read(photoDetailScreenProvider.notifier).update((state) => assetEntity);
                  context.push(PhotoDetailScreen.routeName);
                },
                child: Container(
                  width: gridWidth / 4.5,
                  height: gridWidth / 4.5,
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(gridWidth / 4.5 / 4.5),
                    child: SvgPicture.asset(
                      'asset/icons/custom_zoom.svg',
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
              ),
            ),
            if (selectPhotoState == idx)
              Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _onPhotoTap(File photoFile, Size originalImgSize, BuildContext context, WidgetRef ref) async {
    final options = FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
    );
    final faceDetector = FaceDetector(options: options);
    List<Face> faces = await faceDetector.processImage(
      InputImage.fromFile(photoFile),
    );

    if (context.mounted) {
      if (faces.isEmpty) {
        showDialog(
            context: context,
            builder: (context) {
              return const HbTextOnlyDialog(
                title: '올바른 사진을 선택해주세요',
                guide: '사진이 흐리거나 사람이 너무 멀리있으면 얼굴이 인식되지 않을 수 있어요.',
                btnText: '확인',
              );
            });
        ref.read(selectPhotoStateProvider.notifier).update((state) => -1);
      } else if (faces.length > 1) {
        showDialog(
            context: context,
            builder: (context) {
              return const HbTextOnlyDialog(
                title: '올바른 사진을 선택해주세요',
                guide: '여러명이 있는 사진은 헤어 변경이 불가능합니다.',
                btnText: '확인',
              );
            });
        ref.read(selectPhotoStateProvider.notifier).update((state) => -1);
      } else {
        try {
          /// Todo: Image Compress Logic 분리하기
          final Uint8List originImgRawData = photoFile.readAsBytesSync();
          Uint8List compressImgRawData = originImgRawData;
          const int compressSize = 1024;
          double imgWidth = originalImgSize.width;
          double imgHeight = originalImgSize.height;
          if (imgWidth > imgHeight) {
            if (imgWidth > compressSize) {
              compressImgRawData = await FlutterImageCompress.compressWithList(
                originImgRawData,
                minWidth: compressSize,
                minHeight: ((compressSize / imgWidth) * imgHeight).toInt(),
              );
              imgWidth = compressSize.toDouble();
              imgHeight = ((compressSize / imgWidth) * imgHeight).toInt().toDouble();
            } else {
              compressImgRawData = originImgRawData;
            }
          } else {
            if(imgHeight > compressSize){
              compressImgRawData = await FlutterImageCompress.compressWithList(
                originImgRawData,
                minWidth: ((compressSize / imgHeight) * imgWidth).toInt(),
                minHeight: compressSize,
              );
              imgWidth = ((compressSize / imgHeight) * imgWidth).toInt().toDouble();
              imgHeight = compressSize.toDouble();
            } else{
              compressImgRawData = originImgRawData;
            }
          }

          await ref.read(editorStateProvider.notifier).setOriginImage(compressImgRawData);
          ref.read(editorStateProvider.notifier).setImageSize(Size(imgWidth, imgHeight));
          if (ref.read(editorStylePickProvider).hasValue) {
            await ref.read(editorStylePickProvider.notifier).fetchData();
          }

          final bool free = ref.read(editorStateProvider).freeGeneration;
          ref.read(selectPhotoStateProvider.notifier).update((state) => -1);
          if (free) {
            /// Todo: 무료 이미지 생성하기
            if (context.mounted) context.push(EditorResultScreen.routeName);
          } else {
            if (context.mounted) context.push(EditorStylePickScreen.routeName);
          }
        } catch (e) {
          /// Todo: show error dialog
          print(e);
        }
      }
    }
  }
}
