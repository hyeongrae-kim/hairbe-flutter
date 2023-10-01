import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/component/camera_guide_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/view/after_shoot_screen.dart';
import 'package:hairbe_front/haireditor/view/image_crop_screen.dart';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

import '../secure_storage/secure_storage.dart';

class CameraScreen extends ConsumerStatefulWidget {
  final bool? isPlainCamera;
  final bool? isReportCamera;
  final bool? isEditorCamera;

  const CameraScreen({
    this.isPlainCamera,
    this.isReportCamera,
    this.isEditorCamera,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> with WidgetsBindingObserver {
  List<CameraDescription>? cameras;
  CameraController? controller;
  bool isRotating = false;
  bool takePictureState = false;
  String? _errorState;

  // 1 -> front camera, 0 -> rear camera
  int currentCameraIndex = 1;

  @override
  void initState() {
    /// GA log screen
    logScreenView('CameraScreen');

    super.initState();
    initCamera();

    /// initState중에 dialog를 실행하면, widget이 전부 render되지않았는데 실행되어 에러를 일으킬 수 있음.
    /// 이를 막기위해 render 끝나자마자 호출하도록 설정.
    // Call your function to show the dialog with a slight delay
    if (widget.isReportCamera == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        FlutterSecureStorage storage = ref.watch(secureStorageProvider);
        String? date = await storage.read(key: "camera_dialog_date");

        if (date == null) {
          showCameraGuideDialog();
        } else {
          DateTime now = DateTime.now();
          DateTime saved = DateTime.parse(date);
          if (now.difference(saved).inDays > 7) {
            showCameraGuideDialog();
          }
        }
      });
    }
  }

  @override
  void dispose() {
    if (controller != null) {
      controller!.dispose();
    }
    super.dispose();
  }

  Future initCamera() async {
    try {
      await availableCameras().then((value) {
        if (value.isEmpty) {
          /// 사용 가능한 카메라가 존재하지 않을 때
          setState(() {
            _errorState = '촬영가능한 카메라가\n존재하지 않습니다.';
          });
        } else {
          cameras = value;
          setCameraController();
        }
      });
    } catch (e) {
      /// 예기치 못한 에러
      setState(() {
        _errorState = '카메라 접근과정에서\n에러가 발생했어요.';
      });
    }
  }

  void showCameraGuideDialog() {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return CameraGuideDialog(
          ref: ref,
          height: screenH / 5 * 3 < screenW ? screenW : screenH / 5 * 3,
        );
      },
    );
  }

  Future setCameraController() async {
    /// initialize the controller.
    try {
      if (controller != null) {
        await controller!.dispose();
      }
      if (cameras!.length == 1) {
        setState(() {
          currentCameraIndex = 0;
        });
        controller = CameraController(
          cameras![0],
          ResolutionPreset.high,
          imageFormatGroup: ImageFormatGroup.jpeg,
          enableAudio: false,
        );
      } else {
        controller = CameraController(
          cameras![currentCameraIndex],
          ResolutionPreset.high,
          imageFormatGroup: ImageFormatGroup.jpeg,
          enableAudio: false,
        );
      }
      await controller!.initialize().then((_) {
        if (mounted) {
          setState(() {
            isRotating = false;
          });
        }
      });
    } on CameraException catch (e) {
      setState(() {
        _errorState = e.code;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_errorState != null) {
      return ErrorScreen(errorText: _errorState!);
    } else {
      return DefaultLayout(
        backgroundColor: Colors.black,
        child: cameraView(),
      );
    }
  }

  Widget cameraView() {
    var platformSize = MediaQuery.of(context).size;
    final screenH = math.max(platformSize.height, platformSize.width);
    double screenW = math.min(platformSize.height, platformSize.width);

    screenW = screenW > BreakPoint.tablet ? BreakPoint.tablet : screenW;

    final ovalW = screenW * 0.54;
    final ovalH = ovalW * 1.3;

    return Stack(
      children: [
        if (!isRotating && controller != null && controller!.value.isInitialized)
          Positioned(
            top: 0,
            child: SizedBox(
              width: screenW,
              child: CameraPreview(controller!),
            ),
          ),
        if (!isRotating && controller != null && controller!.value.isInitialized && widget.isReportCamera == true)
          Positioned(
            top: screenH * 0.75 > ovalH ? (screenH * 0.75 - ovalH) / 2 : screenH * 0.125,
            left: screenW * 0.23,
            child: Container(
              width: ovalW,
              height: screenH * 0.75 > ovalH ? ovalH : screenH * 0.5,
              decoration: const ShapeDecoration(
                shape: OvalBorder(
                  side: BorderSide(
                    color: PRIMARY_BLUE,
                    width: 3.0,
                  ),
                ),
                color: Colors.transparent,
              ),
            ),
          ),
        Positioned(
          bottom: 0,
          child: cameraControlBar(screenW, screenH),
        ),
      ],
    );
  }

  Widget cameraControlBar(screenW, screenH) {
    return Container(
      width: screenW,
      height: screenH * 0.25,
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              width: (screenW / 4.5) / 2,
              height: (screenW / 4.5) / 2,
              decoration: const BoxDecoration(
                color: LIGHT_GREY,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close),
            ),
          ),

          /// Take photo button
          GestureDetector(
            onTap: () async {
              if (controller == null || isRotating || takePictureState) {
                return;
              }
              setState(() {
                takePictureState=true;
              });

              logButtonClick('TakePhotoButton');
              takePicture(screenW, screenH);
            },
            child: Container(
              width: screenW / 4.5,
              height: screenW / 4.5,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.black,
                  width: 4.0,
                ),
              ),
            ),
          ),

          /// Rotate camera button
          GestureDetector(
            onTap: () {
              if (controller == null || isRotating) {
                return;
              }

              logButtonClick('RotateCameraButton');

              rotateCamera();
            },
            child: Container(
              width: (screenW / 4.5) / 2,
              height: (screenW / 4.5) / 2,
              decoration: const BoxDecoration(
                color: LIGHT_GREY,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.flip_camera_android_outlined),
            ),
          ),
        ],
      ),
    );
  }

  void moveNextPage(File imgFile, double screenW, double screenH) async {
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            if (widget.isReportCamera == true) {
              return AfterShootScreen(imgFile: imgFile);
            } else if (widget.isEditorCamera == true) {
              return ImageCropScreen(
                imgFile: imgFile,
              );
            } else {
              return const ErrorScreen(errorText: '카메라 오류');
            }
          },
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // 애니메이션 없이 새로운 route로 이동합니다.
            // 이동 전후의 화면을 투명하게 만들어 반짝임을 제거합니다.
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
  }

  void takePicture(double screenW, double screenH) async {
    /// A capture is already pending, do nothing.
    if (controller!.value.isTakingPicture) {
      return;
    }
    XFile imgFile;

    /// Take a photo
    try {
      await controller!.setFlashMode(FlashMode.off);
      imgFile = await controller!.takePicture();
    } catch (e) {
      setState(() {
        _errorState = '카메라 촬영에 오류가 있습니다.';
      });
      return;
    }

    String imgPath = imgFile.path;
    File originFile = File(imgPath);
    try {
      /// 이미지 데이터 변환
      Uint8List imageBytes = await originFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null) {
        setState(() {
          _errorState = '파일 변환과정에서 오류가 있습니다.';
        });
        return;
      }
      int imgWidth = image.width;
      int imgHeight = image.height;

      /// 안드로이드 카메라 Auto Rotate 이슈 해결
      image = img.bakeOrientation(image);
      // final exifData = await readExifFromBytes(imageBytes);
      // print(exifData['Image Orientation']?.printable);
      // if (exifData['Image Orientation'] != null) {
      //   if (exifData['Image Orientation']!.printable.contains('90')) {
      //     img.Image fixedImage = img.copyRotate(image, angle: 90);
      //     originFile.writeAsBytesSync(img.encodeJpg(fixedImage), mode: FileMode.write);
      //   } else if (exifData['Image Orientation']!.printable.contains('180')) {
      //     img.Image fixedImage = img.copyRotate(image, angle: 180);
      //     originFile.writeAsBytesSync(img.encodeJpg(fixedImage), mode: FileMode.write);
      //   }
      // } else{
      //   setState(() {
      //     _errorState = '파일 변환과정에서 오류가 있습니다.';
      //   });
      //   return;
      // }
      /// 사진 크롭하기
      image = img.copyCrop(image, x: 0, y: 0, width: imgWidth, height: ((imgWidth/screenW)*screenH*0.75).toInt());
      originFile.writeAsBytesSync(img.encodeJpg(image), mode: FileMode.write);


      /// 셀프 카메라는 기본이 좌우반전이라, 좌우반전 넣어줘야함
      if (currentCameraIndex == 1){
        image = img.flipHorizontal(image);
        originFile.writeAsBytesSync(img.encodeJpg(image), mode: FileMode.write);
      }

      setState(() {
        isRotating = false;
        takePictureState = false;
      });
      moveNextPage(originFile, screenW, screenH);
    } catch (e) {
      setState(() {
        _errorState = '파일 변환과정에서 오류가 있습니다.';
      });
      return;
    }
  }

  void rotateCamera() async {
    setState(() {
      isRotating = true;
      currentCameraIndex = (currentCameraIndex + 1) % 2;
    });
    await setCameraController();
    setState(() {
      isRotating = false;
    });
  }

  // Future<File?> fixImageRotate(File image) async {
  //   File fixedImageFile = image;
  //
  //   Uint8List imageBytes = await image.readAsBytes();
  //   final exifData = await readExifFromBytes(imageBytes);
  //   final originalImage = img.decodeImage(imageBytes);
  //
  //   if (exifData['Image Orientation']!.printable.contains('90')) {
  //     final fixedImage = img.copyRotate(originalImage, angle: 90);
  //     fixedImageFile.writeAsBytesSync(img.encodeJpg(fixedImage), mode: FileMode.writeOnly);
  //   } else if (exifData['Image Orientation']!.printable.contains('180')) {
  //     final fixedImage = img.copyRotate(originalImage, angle: 180);
  //     fixedImageFile.writeAsBytesSync(img.encodeJpg(fixedImage), mode: FileMode.writeOnly);
  //   }
  //   final bytes = await fixedImageFile.readAsBytes();
  //   final exData = await readExifFromBytes(bytes);
  //   print(exData['Image Orientation']);
  //
  //   return fixedImageFile;
  // }
}
