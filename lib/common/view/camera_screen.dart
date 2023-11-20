import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/camera_guide_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/model/face_from_user_model.dart';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../faceshape/provider/face_from_user_provider.dart';
import '../storages/storages.dart';

class CameraScreen extends ConsumerStatefulWidget {
  final String type;

  const CameraScreen({
    required this.type,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> with WidgetsBindingObserver {
  List<CameraDescription>? cameras;
  CameraController? controller;
  String? _errorState;

  bool loading = true;
  bool cropping = false;
  File? photo;

  // 1 -> front camera, 0 -> rear camera
  int currentCameraIndex = 1;

  Future<void> disposeCamera() async {
    if (controller != null) {
      await controller!.dispose();
    }
  }

  @override
  void initState() {
    /// GA log screen
    logScreenView('CameraScreen');

    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initCamera();

    /// initState중에 dialog를 실행하면, widget이 전부 render되지않았는데 실행되어 에러를 일으킬 수 있음.
    /// 이를 막기위해 render 끝나자마자 호출하도록 설정.
    if (widget.type == CAMERA_TYPE_REPORT) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        SharedPreferences pref = await ref.read(prefProvider);
        await pref.reload();

        final String? date = pref.getString(CAMERA_DIALOG_DATE_KEY);
        final String language = pref.getString(LANGUAGE_CODE_KEY) ?? ENGLISH;

        if (date == null) {
          showCameraGuideDialog(language);
        } else {
          DateTime now = DateTime.now();
          DateTime saved = DateTime.parse(date);
          if (now.difference(saved).inDays > 7) {
            showCameraGuideDialog(language);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    disposeCamera();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = controller;

    // App state changed before we got the chance to initialize.
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    /// app background 작동 시 카메라 dispose
    if (state == AppLifecycleState.inactive) {
      setState(() {
        loading = true;
      });
      disposeCamera();
    } else if (state == AppLifecycleState.resumed) {
      initCamera();
    }
    super.didChangeAppLifecycleState(state);
  }

  Future initCamera() async {
    try {
      await availableCameras().then((value) {
        if (value.isEmpty) {
          /// 사용 가능한 카메라가 존재하지 않을 때
          setState(() {
            _errorState = Intl.message('errorMsgCamera');
          });
        } else {
          cameras = value;
          setCameraController();
        }
      });
    } catch (e) {
      /// 예기치 못한 에러
      setState(() {
        _errorState = Intl.message('errorMsgCamera');
      });
    }
  }

  void showCameraGuideDialog(String language) {
    final screenH = MediaQuery.of(context).size.height;
    // final screenW = MediaQuery.of(context).size.width;
    final tmpHeight = screenH * 0.55;
    final dialogHeight = GUIDE_DIALOG_MAX_HEIGHT < tmpHeight ? GUIDE_DIALOG_MAX_HEIGHT : tmpHeight;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return CameraGuideDialog(
          height: dialogHeight,
          language: language,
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
          imageFormatGroup: Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420,
          enableAudio: false,
        );
      } else {
        controller = CameraController(
          cameras![currentCameraIndex],
          ResolutionPreset.high,
          imageFormatGroup: Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420,
          enableAudio: false,
        );
      }
      await controller!.initialize().then((_) {
        if (mounted) {
          setState(() {
            loading = false;
          });
        }
      }).catchError((Object e) {
        setState(() {
          _errorState = Intl.message('errorMsgCamera');
        });
      });
    } on CameraException catch (e) {
      setState(() {
        _errorState = Intl.message('errorMsgCamera');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var platformSize = MediaQuery.of(context).size;
    final double screenH = math.max(platformSize.height, platformSize.width);
    final double screenW = math.min(platformSize.height, platformSize.width);
    final double ovalW = screenW * 0.54;
    final double ovalH = ovalW * 1.3;
    final double spaceH = screenH * 0.75 > ovalH ? (screenH * 0.75 - ovalH) / 2 : screenH * 0.125;

    if (_errorState != null) {
      return ErrorScreen(errorText: _errorState!);
    } else {
      return DefaultLayout(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            renderCameraView(
              screenW: screenW,
              screenH: screenH,
              ovalW: ovalW,
              ovalH: ovalH,
            ),
            Positioned(
              bottom: 0,
              child: photo == null
                  ? cameraControlBar(screenW, screenH)
                  : completeTakePhotoBar(
                      screenW: screenW,
                      screenH: screenH,
                      spaceH: spaceH,
                      ovalH: ovalH,
                    ),
            ),
          ],
        ),
      );
    }
  }

  Widget renderCameraView({
    required double screenW,
    required double screenH,
    required double ovalW,
    required double ovalH,
  }) {
    if (photo != null) {
      return Positioned(
        top: 0,
        child: Image.file(
          photo!,
          width: screenW,
          fit: BoxFit.fitWidth,
        ),
      );
    }
    return Stack(
      children: [
        if (!loading && controller != null && controller!.value.isInitialized)
          Positioned(
            top: 0,
            child: SizedBox(
              width: screenW,
              child: CameraPreview(controller!),
            ),
          ),
        if (!loading && controller != null && controller!.value.isInitialized && widget.type == CAMERA_TYPE_REPORT)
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
      ],
    );
  }

  Widget cameraControlBar(screenW, screenH) {
    final double smallButtonSize = (screenW / 4.5) / 2;
    final double mainButtonSize = (screenW / 4.5);
    final double iconSize = smallButtonSize / 2.5;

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
              context.pop();
            },
            child: Container(
              width: smallButtonSize,
              height: smallButtonSize,
              decoration: const BoxDecoration(
                color: LIGHT_GREY,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: iconSize,
              ),
            ),
          ),

          /// Take photo button
          GestureDetector(
            onTap: () async {
              if (controller == null || loading) {
                return;
              }
              logButtonClick('TakePhotoButton');

              setState(() {
                loading = true;
              });

              if (widget.type == CAMERA_TYPE_REPORT) {
                final bool randBool = math.Random().nextBool();
                Chin randChin = Chin.SQUARE;
                if (randBool) {
                  final int index = math.Random().nextInt(3) + 2;
                  randChin = Chin.values[index];
                } else {
                  final int index = math.Random().nextInt(4);
                  randChin = Chin.values[index];
                }
                ref.read(faceFromUserProvider.notifier).changeChin(randChin);
                ref.read(faceFromUserProvider.notifier).changeCheek(randBool);
              }
              await takePicture(screenW, screenH);
            },
            child: Container(
              width: mainButtonSize,
              height: mainButtonSize,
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
            onTap: () async {
              if (controller == null || loading) {
                return;
              }
              logButtonClick('RotateCameraButton');

              setState(() {
                loading = true;
                currentCameraIndex = (currentCameraIndex + 1) % 2;
              });
              await setCameraController();
              setState(() {
                loading = false;
              });
            },
            child: Container(
              width: smallButtonSize,
              height: smallButtonSize,
              decoration: const BoxDecoration(
                color: LIGHT_GREY,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.flip_camera_android_outlined,
                size: iconSize,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget completeTakePhotoBar({
    required double screenW,
    required double screenH,
    required double spaceH,
    required double ovalH,
  }) {
    return Container(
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
              setState(() {
                photo = null;
              });
            },
            child: Text(
              Intl.message('cancelButton'),
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w500,
                fontSize: 17.0,
              ),
            ),
          ),
          SizedBox(width: screenW * 0.2),
          GestureDetector(
            onTap: () async {
              if (widget.type == CAMERA_TYPE_REPORT) {
                if (cropping) return;
                final tempDir = await ref.read(tempDirProvider);
                String tempDirPath = tempDir.path;

                Uint8List imageBytes = await photo!.readAsBytes();
                img.Image? image = img.decodeImage(imageBytes);
                if (image == null) {
                  return;
                }
                setState(() {
                  cropping = true;
                });
                try {
                  ref.read(faceFromUserProvider.notifier).changeOriginalImageFile(photo!);

                  if (!Directory('$tempDirPath/ReportTempPhotos').existsSync()) {
                    await Directory('$tempDirPath/ReportTempPhotos').create();
                  }
                  int width = image.width;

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

                  setState(() {
                    cropping = false;
                  });
                  if (context.mounted) context.pushReplacement('/cheekbone');
                } catch (e) {
                  setState(() {
                    cropping = false;
                  });
                  if (context.mounted) {
                    context.pushReplacement(Uri(path: '/error', queryParameters: {'error_text': Intl.message('errorMsgImageProcess')}).toString());
                  }
                }
              } else {
                context.pushReplacement(Uri(path: '/image_crop', queryParameters: {'image_path': photo!.path}).toString());
              }
            },
            child: Text(
              Intl.message('confirmButton'),
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w500,
                fontSize: 17.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> takePicture(double screenW, double screenH) async {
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
        _errorState = Intl.message('errorMsgTakePhoto');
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
          _errorState = Intl.message('errorMsgTakePhoto');
        });
        return;
      }
      int imgWidth = image.width;
      int imgHeight = image.height;

      /// 카메라 Auto Rotate 이슈 해결
      image = img.bakeOrientation(image);

      /// 셀프 카메라는 기본이 좌우반전이라, 좌우반전 넣어줘야함
      if (currentCameraIndex == 1) {
        image = img.flipHorizontal(image);
        originFile.writeAsBytesSync(img.encodeJpg(image), mode: FileMode.write);
      }

      /// 사진 크롭하기
      image = img.copyCrop(image, x: 0, y: 0, width: imgWidth, height: ((imgWidth / screenW) * screenH * 0.75).toInt());
      originFile.writeAsBytesSync(img.encodeJpg(image), mode: FileMode.write);
      setState(() {
        loading = false;
        photo = originFile;
      });
    } catch (e) {
      setState(() {
        _errorState = Intl.message('errorMsgTakePhoto');
      });
      return;
    }
  }
}
