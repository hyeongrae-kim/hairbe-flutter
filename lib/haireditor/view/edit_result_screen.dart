import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/component/skeleton_widget.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/haireditor/component/circle_button.dart';
import 'package:hairbe_front/haireditor/component/save_complete_dialog.dart';
import 'package:hairbe_front/haireditor/utills/check_editor_state.dart';
import 'package:hairbe_front/haireditor/utills/editor_prefs_clear.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import '../../common/const/colors.dart';
import '../provider/hair_editor_state_provider.dart';

class EditResultScreen extends ConsumerWidget {
  const EditResultScreen({
    Key? key,
  }) : super(key: key);

  final bool showDialog = false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    final spaces = MediaQuery.of(context).padding.top + MediaQuery.of(context).padding.bottom + AppBar().preferredSize.height;
    final bottomH = screenH - (screenW + spaces);

    final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);

    return WillPopScope(
      onWillPop: () async {
        if (hairEditorState == HairEditorState.loading) {
          return false;
        } else {
          ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
          editorPrefsClear();
          return true;
        }
      },
      child: DefaultLayout(
        backgroundColor: Colors.white,
        appbar: _appbar(context, ref),
        child: SafeArea(
          top: true,
          bottom: true,
          child: Column(
            children: [
              Stack(
                children: [
                  const _ResultImage(),
                  if (hairEditorState != HairEditorState.complete) const _CustomLoadingIndicator(),
                ],
              ),
              SizedBox(
                height: bottomH,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Buttons(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _appbar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        onPressed: () {
          HairEditorState state = ref.read(hairEditorStateProvider);
          final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
          if (state == HairEditorState.loading) {
            for (var i = length; i > 0; i--) {
              String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
              if (routeName != '/editor') {
                context.pop();
              } else {
                break;
              }
            }
          } else {
            ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
            editorPrefsClear();
            for (var i = length; i > 0; i--) {
              String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
              if (routeName != '/hair_editor' && routeName!='/' && GoRouter.of(context).canPop()) {
                context.pop();
              } else {
                break;
              }
            }
          }
        },
        icon: Icon(
          ref.read(hairEditorStateProvider) == HairEditorState.loading ? Icons.home_rounded : Icons.arrow_back_ios_outlined,
          color: Colors.black,
          size: 24.0,
        ),
      ),
    );
  }
}

class _CustomLoadingIndicator extends ConsumerStatefulWidget {
  const _CustomLoadingIndicator({Key? key}) : super(key: key);

  @override
  ConsumerState<_CustomLoadingIndicator> createState() => _CustomLoadingIndicatorState();
}

class _CustomLoadingIndicatorState extends ConsumerState<_CustomLoadingIndicator> {
  Timer? _timer;
  int percentage = 0;

  @override
  void initState() {
    super.initState();
    setPercentage();
  }

  @override
  void dispose() {
    if (_timer != null) {
      _timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);

    if (hairEditorState == HairEditorState.complete) {
      setState(() {
        percentage = 100;
      });
    }

    return AnimatedOpacity(
      opacity: hairEditorState == HairEditorState.loading ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: Container(
        width: screenW,
        height: screenW,
        color: Colors.black.withOpacity(0.5),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 10,
                    ),
                  ),
                ),
              ],
            ),
            Center(
              child: Text(
                '${percentage.toString()}%',
                style: const TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void setPercentage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    int? waitRank = prefs.getInt('wait_rank');
    String? startTimeTmp = prefs.getString('start_time');
    if (waitRank == null || startTimeTmp == null) {
      /// Todo error
      return;
    }

    final int time = 4 + 4 * waitRank;
    final intervalTime = time * 1000 / 100;
    final startTime = DateTime.parse(startTimeTmp);
    final currentTime = DateTime.now();
    final diff = currentTime.difference(startTime).inMilliseconds;
    if (diff > 0) {
      setState(() {
        percentage = diff ~/ intervalTime >= 100 ? 99 : diff ~/ intervalTime;
      });
    }

    if (percentage != 100) {
      _timer = Timer.periodic(
        Duration(milliseconds: intervalTime.toInt()),
        (timer) {
          setState(() {
            if (percentage < 100) {
              if (percentage == 99 && ref.read(hairEditorStateProvider) != HairEditorState.complete) {
                return;
              } else {
                percentage += 1;
              }
            }
          });
        },
      );
    }
  }
}

class _ResultImage extends ConsumerStatefulWidget {
  const _ResultImage({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<_ResultImage> createState() => _ResultImageState();
}

class _ResultImageState extends ConsumerState<_ResultImage> with WidgetsBindingObserver {
  bool showDialog = false;

  @override
  void initState() {
    super.initState();
    logScreenView('EditorResultLoadingScreen');
    WidgetsBinding.instance.addObserver(this);
    checkFCMErrorState();
  }

  void checkFCMErrorState() async {
    /// 완료받아서 들어올 시 검사안함
    if(ref.read(hairEditorStateProvider) == HairEditorState.complete){
      return;
    }
    SharedPreferences? pref = ref.read(prefProvider);
    if (pref == null) {
      return;
    }
    await pref.reload();
    int? seconds = pref.getInt('wait_rank');
    if (seconds == null) {
      return;
    }

    await Future.delayed(Duration(seconds: (seconds + 1) * 4 * 2)).then((value) async {
      SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.reload();
      bool? updated = pref.getBool('image_updated');

      if (updated == null || updated == true) {
        return;
      } else {
        await checkEditorState(ref);
        await pref.reload();
        bool? updated = pref.getBool('image_updated');
        if(updated==false){
          editorPrefsClear();
          if (context.mounted) showErrorDialog(context, '서버 에러로 인해\n이미지를 불러오지 못했습니다.\n이미지를 다시 생성해주세요.');
        }
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      if(ref.read(hairEditorStateProvider)!=HairEditorState.complete){
        checkEditorState(ref);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    SharedPreferences? prefs = ref.read(prefProvider);
    String beforeImgPath = 'none';
    if (prefs != null) {
      String? tmp = prefs.getString('before_image');
      if (tmp != null) {
        beforeImgPath = tmp;
      }
    }
    final screenW = MediaQuery.of(context).size.width;
    final hairEditorState = ref.watch(hairEditorStateProvider);
    final appDirPath = ref.read(appDirPathProvider);
    final resultImgPath = '${appDirPath!}/ResultImages/resultImg.png';

    if (hairEditorState == HairEditorState.complete) {
      logScreenView('EditorGetResultScreen');
      editorPrefsClear();
    }

    return Stack(
      children: [
        renderBeforeImage(screenW, beforeImgPath),
        AnimatedOpacity(
          opacity: hairEditorState != HairEditorState.complete ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 1500),
          child: hairEditorState != HairEditorState.complete
              ? Container(
                  color: Colors.transparent,
                )
              : SizedBox(
                  width: screenW,
                  child: Image.file(
                    File(resultImgPath),
                    fit: BoxFit.fitWidth,
                  ),
                ),
        ),
      ],
    );
  }

  Widget renderBeforeImage(double screenW, String beforeImgPath) {
    if (beforeImgPath == 'none' || !File(beforeImgPath).existsSync()) {
      return SkeletonWidget(width: screenW, height: screenW, radius: 0);
    } else if (beforeImgPath == 'error') {
      return Container(
        width: screenW,
        height: screenW,
        color: LIGHT_GREY,
        child: const Center(
          child: Text(
            '저장 공간에 문제가 발생했습니다.',
            style: TextStyle(
              fontSize: 17.0,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
        ),
      );
    } else {
      return SizedBox(
        width: screenW,
        child: Image.file(File(beforeImgPath)),
      );
    }
  }
}

class _Buttons extends ConsumerStatefulWidget {
  const _Buttons({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<_Buttons> createState() => _ButtonsState();
}

class _ButtonsState extends ConsumerState<_Buttons> {
  bool clickSave = false;

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double buttonSize = screenW / 3.5;
    final double iconSize = buttonSize / 2.5;
    final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);

    return AnimatedOpacity(
      opacity: hairEditorState == HairEditorState.loading ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 500),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              String? appDirPath = ref.read(appDirPathProvider);
              XFile file = XFile('$appDirPath/ResultImages/resultImg.png');
              Share.shareXFiles([file]);
            },
            child: CircleButton(
              buttonSize: buttonSize,
              buttonColor: LIGHT_GREY,
              iconSize: iconSize,
              iconColor: Colors.black,
              icon: Icons.link_rounded,
              buttonName: '공유',
              buttonNameColor: Colors.black,
            ),
          ),
          GestureDetector(
            onTap: () async {
              if (clickSave) {
                return;
              }
              setState(() {
                clickSave = true;
              });
              String? appDirPath = ref.read(appDirPathProvider);
              if (appDirPath == null) {
                setState(() {
                  clickSave = false;
                });
                return;
              }
              if (Platform.isAndroid) {
                DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
                AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
                int androidVersion = int.parse(androidInfo.version.release);

                if (androidVersion < 13) {
                  /// 안드로이드 버전이 티라미슈 미만일 때 (<13)
                  var checkStatus = await Permission.storage.status;
                  if (checkStatus.isDenied) {
                    await [Permission.storage].request();
                    bool isStorageAccepted = await Permission.storage.isGranted;
                    if (isStorageAccepted) {
                      savePhoto(appDirPath);
                    } else {
                      if (context.mounted) showPermissionDialog(context, '사진 저장');
                    }
                  } else if (checkStatus.isPermanentlyDenied) {
                    if (context.mounted) showPermissionDialog(context, '사진 저장');
                  } else {
                    savePhoto(appDirPath);
                  }
                } else {
                  /// 안드로이드 버전이 티라미슈 이상일 때 (>=13)
                  savePhoto(appDirPath);
                }
              } else {
                /// IOS
                savePhoto(appDirPath);
              }
              setState(() {
                clickSave = false;
              });
            },
            child: CircleButton(
              buttonSize: buttonSize,
              buttonColor: PRIMARY_BLUE,
              iconSize: iconSize,
              iconColor: Colors.white,
              icon: Icons.save_alt_rounded,
              buttonName: '저장',
              buttonNameColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> savePhoto(String appDirPath) async {
    Uint8List imageBytes = File('$appDirPath/ResultImages/resultImg.png').readAsBytesSync();
    final result = await ImageGallerySaver.saveImage(imageBytes, quality: 100);
    // final result = await ImageGallerySaver.saveFile(
    //   '$appDirPath/ResultImages/resultImg.png',
    // );
    if (context.mounted) showSaveCompleteDialog(context, result['isSuccess']);
  }
}

// Widget saveDialog() {
//   return Container(
//     width: 128.0,
//     height: 40.0,
//     decoration: BoxDecoration(
//       color: PRIMARY_BLUE.withOpacity(0.5),
//       borderRadius: BorderRadius.circular(16.0),
//     ),
//     child: const Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         Icon(
//           Icons._circle_outline_rounded,
//           color: Colors.white,
//           size: 17.0,
//         ),
//         SizedBox(width: 10.0),
//         Text(
//           '저장완료!',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 13.0,
//             fontWeight: FontWeight.w400,
//           ),
//         )
//       ],
//     ),
//   );
// }
// void _showSaveDialog() {
//   setState(() {
//     _showDialog = true;
//   });
//
//   // Wait for a certain duration before hiding the dialog
//   Future.delayed(const Duration(seconds: 2), () {
//     setState(() {
//       _showDialog = false;
//     });
//   });
// }
// Positioned(
//   top: 24.0,
//   left: screenW / 2 - 64,
//   child: AnimatedOpacity(
//     opacity: showDialog ? 1.0 : 0.0,
//     duration: const Duration(
//       milliseconds: 600,
//     ),
//     curve: showDialog ? Curves.easeIn : Curves.easeOut,
//     child: saveDialog(),
//   ),
// ),
