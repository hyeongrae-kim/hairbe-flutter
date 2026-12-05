import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_state_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_text_only_dialog.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:image/image.dart' as img;

class HbCameraScreen extends ConsumerStatefulWidget {
  static String get routeName => '/HbCamera';

  const HbCameraScreen({super.key});

  @override
  ConsumerState<HbCameraScreen> createState() => _HbCameraScreenState();
}

class _HbCameraScreenState extends ConsumerState<HbCameraScreen> with WidgetsBindingObserver {
  List<CameraDescription> _cameras = <CameraDescription>[];
  CameraController? controller;
  XFile? _imageFile;
  double _minAvailableZoom = 1.0;
  double _maxAvailableZoom = 1.0;
  double _currentScale = 1.0;
  double _baseScale = 1.0;

  // Counting pointers (number of user fingers on screen)
  int _pointers = 0;
  CameraDescription? _currentCameraDescription;

  bool _showFlashMenu = false;
  String? _cameraErrorMessage;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    getAvailableCameras();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (controller != null) controller!.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = controller;

    // App state changed before we got the chance to initialize.
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      // focus를 잃었을 때. 가령 앱 사용중 전화가 오거나 system dialog가 나왔을 경우
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      // focus를 잃었다가 다시 되찾았을 때
      _initializeCameraController(cameraController.description);
    }
    super.didChangeAppLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;
    final fromTopSize = topPadding + appbarSize;
    final screenW = MediaQuery.sizeOf(context).width;
    final screenH = MediaQuery.sizeOf(context).height;
    final cameraH = screenW * (4 / 3);
    final controlBarH = screenH - fromTopSize - cameraH;

    return Scaffold(
        backgroundColor: Colors.white,
        body: Stack(children: [
          Positioned(top: 0, left: 0, right: 0, child: _header(screenW, fromTopSize)),
          if (_imageFile == null) Positioned(top: fromTopSize, left: 0, child: _cameraPreviewWidget(screenW, cameraH)),
          if (_imageFile != null) Positioned(top: fromTopSize, left: 0, child: _resultImage(screenW)),
          if (_imageFile == null) Positioned(bottom: 0, left: 0, right: 0, child: _controlBar(controlBarH)),
          if (_imageFile != null) Positioned(bottom: 0, left: 0, right: 0, child: _photoConfirmBar(controlBarH)),
        ]));
  }

  Widget _header(double width, double height) {
    FlashMode? flashMode = controller?.value.flashMode;
    return Padding(
        padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 20.0),
        child: Container(
            width: width,
            height: height,
            color: Colors.white,
            child: _imageFile == null
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          _showFlashMenu = !_showFlashMenu;
                          setState(() {});
                        },
                        child: Icon(
                          flashMode == FlashMode.off ? Icons.flash_off_rounded : Icons.flash_on_rounded,
                          size: 25.0,
                          color: flashMode == FlashMode.always ? HbColor.primaryColor : Colors.black,
                        ),
                      ),
                      if (_showFlashMenu)
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  if (controller == null) return;
                                  await controller!.setFlashMode(FlashMode.auto);
                                  _showFlashMenu = false;
                                  setState(() {});
                                },
                                child: Text(
                                  '자동',
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w400,
                                    color: flashMode == FlashMode.auto ? HbColor.primaryColor : Colors.black,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  if (controller == null) return;
                                  await controller!.setFlashMode(FlashMode.always);
                                  _showFlashMenu = false;
                                  setState(() {});
                                },
                                child: Text(
                                  '켬',
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w400,
                                    color: flashMode == FlashMode.always ? HbColor.primaryColor : Colors.black,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  if (controller == null) return;
                                  await controller!.setFlashMode(FlashMode.off);
                                  _showFlashMenu = false;
                                  setState(() {});
                                },
                                child: Text(
                                  '끔',
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w400,
                                    color: flashMode == FlashMode.off ? HbColor.primaryColor : Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                : Container()));
  }

  Widget _resultImage(double screenW) {
    return Image.file(
      File(_imageFile!.path),
      width: screenW,
      fit: BoxFit.fitWidth,
    );
  }

  Widget _cameraPreviewWidget(double width, double height) {
    final CameraController? cameraController = controller;

    if (_cameraErrorMessage != null) {
      return Container(
          color: Colors.black,
          width: width,
          height: height,
          child: Center(
              child: Text(_cameraErrorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17.0,
                    fontWeight: FontWeight.w500,
                  ))));
    } else if (cameraController == null || !cameraController.value.isInitialized) {
      return Container(
        color: Colors.black,
        width: width,
        height: height,
      );
    } else {
      return Container(
          width: width,
          color: Colors.black,
          child: Listener(
              onPointerDown: (_) => _pointers++,
              onPointerUp: (_) => _pointers--,
              child: CameraPreview(controller!, child: LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: _handleScaleStart,
                  onScaleUpdate: _handleScaleUpdate,
                );
              }))));
    }
  }

  Widget _controlBar(double height) {
    final miniIconSize = height / 5;
    final takePhotoButtonSize = height / 2.5;
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () {
                context.pop();
              },
              child: Text('취소', style: HbTypos.cameraButtonTextStyle),
            ),
            GestureDetector(
              onTap: () async {
                if (controller == null || controller!.value.isTakingPicture) return;

                _imageFile = await controller!.takePicture();

                Uint8List bytes = File(_imageFile!.path).readAsBytesSync();
                img.Image? image = img.decodeImage(bytes);

                /// Todo: error logging
                if (image == null) {
                  showImageErrorDialog();
                  return;
                }

                // image 회전 오류 수정 및 셀카모드일때 좌우반전
                image = img.bakeOrientation(image);
                if (_currentCameraDescription!.lensDirection == CameraLensDirection.front) {
                  image = img.flipHorizontal(image);
                  File(_imageFile!.path).writeAsBytesSync(img.encodeJpg(image), mode: FileMode.write);
                }

                if (mounted) setState(() {});
              },
              child: Container(
                width: takePhotoButtonSize,
                height: takePhotoButtonSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: HbColor.primaryColor, width: 7.0),
                ),
              ),
            ),
            GestureDetector(
              onTap: () async {
                await _rotateCamera();
              },
              child: Container(
                width: miniIconSize,
                height: miniIconSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(0.5),
                ),
                child: const Icon(Icons.flip_camera_android_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoConfirmBar(double height) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () {
                _imageFile = null;
                setState(() {});
              },
              child: Text('다시시도', style: HbTypos.cameraButtonTextStyle),
            ),
            GestureDetector(
              onTap: () async {
                if (_imageFile == null || _loading) return;
                setState(() {
                  _loading = true;
                });
                await _confirmPhoto();
                setState(() {
                  _loading = false;
                });
              },
              child: Text('  확인  ', style: HbTypos.cameraButtonTextStyle),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _rotateCamera() async {
    if (_cameras.length == 1) return;
    CameraDescription? temp;
    if (_currentCameraDescription!.lensDirection == CameraLensDirection.front) {
      for (final cd in _cameras) {
        if (cd.lensDirection == CameraLensDirection.back) temp = cd;
      }
      if (temp == null) return;
    } else {
      for (final cd in _cameras) {
        if (cd.lensDirection == CameraLensDirection.front) temp = cd;
      }
      if (temp == null) return;
    }
    _currentCameraDescription = temp;
    await _initializeCameraController(_currentCameraDescription!);
  }

  Future<void> _confirmPhoto() async {
    img.Image? image = await img.decodeImageFile(_imageFile!.path);
    // Todo: error logging
    if (image == null) {
      showImageErrorDialog();
      return;
    }

    double cameraRatio = image.width / image.height;
    int result = 0;
    if (cameraRatio < 3 / 4) {
      img.Image croppedImg = img.copyCrop(image, x: 0, y: 0, width: image.width, height: image.width * 4 ~/ 3);
      imageCache.clear();
      File(_imageFile!.path).writeAsBytesSync(img.encodeJpg(croppedImg), mode: FileMode.write);
      try {
        result = await ref
            .read(editorStateProvider.notifier)
            .setOriginImage(File(_imageFile!.path), Size(croppedImg.width.toDouble(), croppedImg.height.toDouble()), false);
      } catch (e) {
        if (mounted) {
          showDialog(
              context: context,
              builder: (context) {
                return const HbErrorDialog(errorType: '사진 검증 오류', errorText: '유효한 사진인지 검사하던 중\n에러가 발생하였습니다.');
              });
        }
      }
    } else {
      try {
        result = await ref
            .read(editorStateProvider.notifier)
            .setOriginImage(File(_imageFile!.path), Size(image.width.toDouble(), image.height.toDouble()), false);
      } catch (e) {
        if (mounted) {
          showDialog(
              context: context,
              builder: (context) {
                return const HbErrorDialog(errorType: '사진 검증 오류', errorText: '유효한 사진인지 검사하던 중\n에러가 발생하였습니다.');
              });
        }
      }
    }

    if (result == 0 && mounted) {
      showDialog(
          context: context,
          builder: (context) {
            return const HbTextOnlyDialog(title: '올바른 사진을 선택해주세요', guide: '사진이 흐리거나 사람이 너무 멀리있으면 얼굴이 인식되지 않을 수 있어요.', btnText: '확인');
          });
    } else if (result > 1 && mounted) {
      showDialog(
          context: context,
          builder: (context) {
            return const HbTextOnlyDialog(title: '올바른 사진을 선택해주세요', guide: '여러명이 있는 사진은 헤어 변경이 불가능합니다.', btnText: '확인');
          });
    } else {
      setState(() {});
      if (mounted) context.pop(_imageFile!.path);
    }
  }

  void showImageErrorDialog() {
    if (mounted) {
      showDialog(
          context: context,
          builder: (context) {
            return const HbTextOnlyDialog(title: 'ERROR!', guide: '이미지 처리 중 에러가 발생하였습니다.', btnText: '확인');
          });
    }
  }

  Future<void> getAvailableCameras() async {
    await availableCameras().then((value) {
      _cameras = value;
      if (_cameras.isEmpty) {
        // Todo: error logging
        _cameraErrorMessage = '사용 가능한 카메라가 없습니다.';
        Future.microtask(() => setState(() {}));
        return;
      } else if (_cameras.length == 1) {
        _currentCameraDescription = _cameras[0];
      } else {
        for (final cd in _cameras) {
          if (cd.lensDirection == CameraLensDirection.front) _currentCameraDescription = cd;
        }
        _currentCameraDescription ??= _cameras[0];
      }
      _initializeCameraController(_currentCameraDescription!);
    }).catchError((Object e) {
      // Todo : error logging
      _cameraErrorMessage = '카메라 초기화 중 에러가 발생했습니다.';
      Future.microtask(() => setState(() {}));
    });
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _baseScale = _currentScale;
  }

  Future<void> _handleScaleUpdate(ScaleUpdateDetails details) async {
    // When there are not exactly two fingers on screen don't scale
    if (controller == null || _pointers != 2) {
      return;
    }
    _currentScale = (_baseScale * details.scale).clamp(_minAvailableZoom, _maxAvailableZoom);

    await controller!.setZoomLevel(_currentScale);
  }

  void showInSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _initializeCameraController(CameraDescription cameraDescription) async {
    final CameraController cameraController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    controller = cameraController;

    // If the controller is updated then update the UI.
    cameraController.addListener(() {
      if (mounted) {
        setState(() {});
      }
      if (cameraController.value.hasError) {
        // Todo: error logging
        showInSnackBar('Camera error ${cameraController.value.errorDescription}');
        _cameraErrorMessage = cameraController.value.errorDescription;
        Future.microtask(() => setState(() {}));
      }
    });

    try {
      await cameraController.initialize();
      await Future.wait(<Future<Object?>>[
        cameraController.getMaxZoomLevel().then((double value) => _maxAvailableZoom = value),
        cameraController.getMinZoomLevel().then((double value) => _minAvailableZoom = value),
      ]);
    } on CameraException catch (e) {
      switch (e.code) {
        // Todo: error logging
        case 'CameraAccessDenied':
          showInSnackBar('You have denied camera access.');
          _cameraErrorMessage = '카메라 접근 권한이 거부되었습니다.';
          Future.microtask(() => setState(() {}));
        case 'CameraAccessDeniedWithoutPrompt':
          // iOS only
          showInSnackBar('Please go to Settings app to enable camera access.');
          _cameraErrorMessage = '카메라 접근 권한이 거부되었습니다.';
          Future.microtask(() => setState(() {}));
        case 'CameraAccessRestricted':
          // iOS only
          showInSnackBar('Camera access is restricted.');
          _cameraErrorMessage = '카메라 접근이 제한되었습니다.';
          Future.microtask(() => setState(() {}));
        case 'AudioAccessDenied':
          showInSnackBar('You have denied audio access.');
        case 'AudioAccessDeniedWithoutPrompt':
          // iOS only
          showInSnackBar('Please go to Settings app to enable audio access.');
        case 'AudioAccessRestricted':
          // iOS only
          showInSnackBar('Audio access is restricted.');
        default:
          _showCameraException(e);
          _cameraErrorMessage = '카메라 초기화 중 에러가 발생하였습니다.';
          Future.microtask(() => setState(() {}));
          break;
      }
    }

    if (mounted) setState(() {});
  }

  void _showCameraException(CameraException e) {
    /// Todo: error logging
    showInSnackBar('Error: ${e.code}\n${e.description}');
  }
}
