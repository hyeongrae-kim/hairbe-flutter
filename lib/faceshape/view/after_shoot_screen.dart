import 'dart:io';

import 'package:exif/exif.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_image/flutter_native_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/view/cheekbone_select_screen.dart';
import 'package:image/image.dart' as img;

class AfterShootScreen extends ConsumerStatefulWidget {
  final File imageFile;

  const AfterShootScreen({
    required this.imageFile,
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
              File(widget.imageFile.path),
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
                  onTap: () {
                    /// Todo delete
                    gaEvent('TakePhotoAgainButton', null);

                    logButtonClick('TakePhotoAgainButton');
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => const CameraScreen(),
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
    ImageProperties properties = await FlutterNativeImage.getImageProperties(widget.imageFile.path);
    final int? width = properties.width;
    final int? height = properties.height;
    if (width == null || height == null) {
      /// error screen
      moveErrorScreen('이미지 로딩에 실패하였습니다.');
      return;
    }
    ref.read(faceFromUserProvider.notifier).changeOriginalImageFile(widget.imageFile);

    final ovalW = screenW * 0.54;
    final ovalH = ovalW * 1.3;
    final spaceH = screenH * 0.75 > ovalH ? (screenH * 0.75 - ovalH) / 2 : screenH * 0.125;

    File cheekTmp = await FlutterNativeImage.cropImage(
        widget.imageFile.path, 0, (spaceH * (width / screenW)).toInt(), width, (ovalH * (width / screenW)).toInt());
    File? cheekImageFile = await fixeImageRotate(cheekTmp);
    if (cheekImageFile != null) {
      ref.read(faceFromUserProvider.notifier).changeCheekImageFile(cheekImageFile);
    } else {
      /// error screen
      moveErrorScreen('이미지 로딩에 실패하였습니다.');
      return;
    }

    File chinTmp = await FlutterNativeImage.cropImage(
        widget.imageFile.path,
        0,
        ((spaceH + ovalH / 2) * (width / screenW)).toInt(), // 0.375
        width,
        (ovalH / 2 * (width / screenW)).toInt()); // 0.18
    File? chinImageFile = await fixeImageRotate(chinTmp);
    if (chinImageFile != null) {
      ref.read(faceFromUserProvider.notifier).changeChinImageFile(chinImageFile);
    } else {
      /// error screen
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

  Future<File?> fixeImageRotate(File image) async {
    File fixedImageFile = image;

    Uint8List imageBytes = await image.readAsBytes();
    final exifData = await readExifFromBytes(imageBytes);
    final originalImage = img.decodeImage(imageBytes);
    // print(exifData['Image Orientation']!.printable);

    if (exifData['Image Orientation'] == null || originalImage == null) {
      return null;
    }

    if (exifData['Image Orientation']!.printable.contains('90')) {
      final fixedImage = img.copyRotate(originalImage, angle: 90);
      fixedImageFile.writeAsBytesSync(img.encodeJpg(fixedImage));
    } else if (exifData['Image Orientation']!.printable.contains('180')) {
      final fixedImage = img.copyRotate(originalImage, angle: 180);
      fixedImageFile.writeAsBytesSync(img.encodeJpg(fixedImage));
    }

    return fixedImageFile;
  }
}
