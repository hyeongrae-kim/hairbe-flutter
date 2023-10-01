import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/view/cheekbone_select_screen.dart';
import 'package:image/image.dart' as img;

class AfterShootScreen extends ConsumerStatefulWidget {
  final File imgFile;

  const AfterShootScreen({
    required this.imgFile,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<AfterShootScreen> createState() => _AfterShootScreenState();
}

class _AfterShootScreenState extends ConsumerState<AfterShootScreen> {
  bool loading = false;

  @override
  void initState() {
    logScreenView('AfterShootScreen');

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    screenW = screenW > BreakPoint.tablet ? BreakPoint.tablet : screenW;

    return DefaultLayout(
      backgroundColor: Colors.white,
      child: imagePreviewScreen(screenW, screenH),
    );
  }

  Widget imagePreviewScreen(double screenW, double screenH) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          child: SizedBox(
            width: screenW,
            child: Image.file(
              File(widget.imgFile.path),
              fit: BoxFit.fitHeight,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          child: Container(
            width: screenW,
            height: screenH * 0.25,
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () async {
                    logButtonClick('TakePhotoAgainButton');
                    await widget.imgFile.delete();
                    if(context.mounted){
                      Navigator.pushReplacement(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => const CameraScreen(isReportCamera: true),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            var begin = Offset.zero;
                            var end = Offset.zero;
                            var tween = Tween(begin: begin, end: end);

                            return SlideTransition(
                              position: animation.drive(tween),
                              child: child,
                            );
                          },
                        ),
                      );
                    }
                  },
                  child: Text(
                    '다시찍기',
                    style: TextStyle(
                      color: loading ? LIGHT_GREY : Colors.black,
                      fontWeight: FontWeight.w500,
                      fontSize: 17.0,
                    ),
                  ),
                ),
                SizedBox(width: screenW * 0.2),
                GestureDetector(
                  onTap: () async {
                    if (loading) {
                      return;
                    }
                    setState(() {
                      loading = true;
                    });
                    cropImages(screenW, screenH);
                  },
                  child: Text(
                    '선택완료',
                    style: TextStyle(
                      color: loading ? LIGHT_GREY : Colors.black,
                      fontWeight: FontWeight.w500,
                      fontSize: 17.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void cropImages(double screenW, double screenH) async {
    try {
      Uint8List imageBytes = await widget.imgFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);
      String? tempDirPath = ref.read(tempDirPathProvider);
      if (image == null || tempDirPath == null) {
        print('error1');
        moveErrorScreen('이미지 로딩에 실패하였습니다.');
        return;
      }
      final int width = image.width;
      final int height = image.height;

      ref.read(faceFromUserProvider.notifier).changeOriginalImageFile(widget.imgFile);

      final ovalW = screenW * 0.54;
      final ovalH = ovalW * 1.3;
      final spaceH = screenH * 0.75 > ovalH ? (screenH * 0.75 - ovalH) / 2 : screenH * 0.125;

      if(!Directory('$tempDirPath/ReportTempPhotos').existsSync()){
        await Directory('$tempDirPath/ReportTempPhotos').create();
      }

      img.Image cheekImgTmp = img.copyCrop(
        image,
        x: 0,
        y: (spaceH * (width / screenW)).toInt(),
        width: width,
        height: (ovalH * (width / screenW)).toInt(),
      );
      imageCache.clear();
      if (File('$tempDirPath/ReportTempPhotos/cheek.jpg').existsSync()) {
        await File('$tempDirPath/ReportTempPhotos/cheek.jpg').delete();
      }
      File cheekFile = await File('$tempDirPath/ReportTempPhotos/cheek.jpg').create();
      cheekFile.writeAsBytesSync(img.encodeJpg(cheekImgTmp));
      ref.read(faceFromUserProvider.notifier).changeCheekImageFile(cheekFile);

      img.Image chinImgTmp = img.copyCrop(
        image,
        x: 0,
        y: ((spaceH + ovalH / 2) * (width / screenW)).toInt(),
        width: width,
        height: (ovalH / 2 * (width / screenW)).toInt(),
      );
      imageCache.clear();
      if (File('$tempDirPath/ReportTempPhotos/chin.jpg').existsSync()) {
        await File('$tempDirPath/ReportTempPhotos/chin.jpg').delete();
      }
      File chinFile = await File('$tempDirPath/ReportTempPhotos/chin.jpg').create();
      chinFile.writeAsBytesSync(img.encodeJpg(chinImgTmp));
      ref.read(faceFromUserProvider.notifier).changeChinImageFile(chinFile);
    } catch (e) {
      moveErrorScreen('이미지 로딩에 실패하였습니다.');
      return;
    }

    moveNextPage();
  }

  void moveNextPage() {
    setState(() {
      loading = false;
    });
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const CheekboneSelectScreen();
        },
      ),
    );
  }

  void moveErrorScreen(String errorString) {
    setState(() {
      loading = false;
    });
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return ErrorScreen(errorText: errorString);
        },
      ),
    );
  }
}
