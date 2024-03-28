import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/default_appbar.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/album_screen.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

import '../../common/component/custom_text_button.dart';
import '../../common/const/colors.dart';
import '../component/editor_dialog.dart';
import '../component/image_generating_dialog.dart';
import '../utills/check_editor_state.dart';

class EditorSelectScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor';

  const EditorSelectScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EditorSelectScreen> createState() => _EditorSelectScreenState();
}

class _EditorSelectScreenState extends ConsumerState<EditorSelectScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    logScreenView('HairEditorSelectScreen');
    checkEditorState(ref);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      checkEditorState(ref);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double screenH = MediaQuery.of(context).size.height;
    final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);
    final String tempDirPath = ref.watch(tempDirProvider).requireValue.path;
    final String appDirPath = ref.watch(appDirProvider).requireValue.path;

    return DefaultLayout(
      appbar: defaultAppBar(
        context: context,
        title: Intl.message('aiHairEditor'),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: ListView(
          children: [
            if (hairEditorState == HairEditorState.complete)
              Column(
                children: [
                  const SizedBox(height: 10.0),
                  GestureDetector(
                    onTap: () async {
                      final SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
                      await pref.reload();
                      logButtonClick('CheckResultImageButton');
                      if (tempDirPath == null || appDirPath == null) {
                        if (context.mounted) showErrorDialog(context, Intl.message('storageRightsDesc'));
                      } else {
                        String? imgName = pref.getString(EDITOR_IMAGE_NAME_KEY);
                        bool? updated = pref.getBool(EDITOR_UPDATE_KEY);
                        if (imgName != null && (updated != null && updated)) {
                          if (context.mounted) {
                            context.push('/edit_result');
                          }
                        } else {
                          String? imgName = pref.getString(EDITOR_IMAGE_NAME_KEY);
                          bool? updated = pref.getBool(EDITOR_UPDATE_KEY);
                          String? part = pref.getString(EDITOR_PART_KEY);
                          if (imgName != null) pref.remove(EDITOR_IMAGE_NAME_KEY);
                          if (updated != null) pref.remove(EDITOR_UPDATE_KEY);
                          if (part != null) pref.remove(EDITOR_PART_KEY);
                          ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
                        }
                      }
                    },
                    child: const _CompletePhotoButton(),
                  ),
                ],
              ),
            const SizedBox(height: 10.0),
            GestureDetector(
              onTap: () async {
                logButtonClick('BangEditorButton');
                if (tempDirPath == null || appDirPath == null) {
                  showErrorDialog(context, Intl.message('storageRightsDesc'));
                } else {
                  if (context.mounted) {
                    if (hairEditorState == HairEditorState.loading) {
                      showImageGeneratingDialog(context);
                      return;
                    }
                    ref.read(hairEditorPartTypeProvider.notifier).update((state) => BANG_EDITOR);
                    checkAlbumPermission(screenH);
                    // selectCameraPhoto(context, screenW);
                  }
                }
              },
              child: EditorAnimationCard(
                beforeImgUrl: 'asset/img/home_editor1-1.png',
                afterImgUrl: 'asset/img/home_editor1-2.png',
                title: Intl.message('bangCreateButtonTitle'),
                description: Intl.message('bangCreateButtonDesc'),
              ),
            ),
            const SizedBox(height: 24.0),
            GestureDetector(
              onTap: () async {
                logButtonClick('MenEditorButton');
                if (tempDirPath == null || appDirPath == null) {
                  showErrorDialog(context, Intl.message('storageRightsDesc'));
                } else {
                  if (context.mounted) {
                    if (hairEditorState == HairEditorState.loading) {
                      showImageGeneratingDialog(context);
                      return;
                    }
                    ref.read(hairEditorPartTypeProvider.notifier).update((state) => MEN_EDITOR);
                    ref.read(hairEditorGenderProvider.notifier).update((state) => Gender.man);
                    checkAlbumPermission(screenH);
                  }
                }
              },
              child: EditorAnimationCard(
                beforeImgUrl: 'asset/img/man_editor4-1.png',
                afterImgUrl: 'asset/img/man_editor4-2.png',
                title: Intl.message('manCreateButtonTitle'),
                description: Intl.message('manCreateButtonDesc'),
              ),
            ),
            const SizedBox(height: 24.0),
            EditorAnimationCard(
              beforeImgUrl: 'asset/img/home_editor2-1.png',
              afterImgUrl: 'asset/img/home_editor2-2.png',
              title: Intl.message('lengthCreateButtonTitle'),
              description: Intl.message('lengthCreateButtonDesc'),
              notLaunch: true,
            ),
            const SizedBox(height: 36.0),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  Intl.message('editorSelectScreenFooterTitle'),
                  style: const TextStyle(
                    fontSize: 24.0,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  Intl.message('editorSelectScreenFooterDesc'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: Color(0xFF6E6E73),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 36.0),
          ],
        ),
      ),
    );
  }

  void checkAlbumPermission(double screenH) async {
    PermissionStatus checkStatus;
    int androidVersion = 13;
    /// 안드로이드 13버전 미만과 이상은 permission check 할 것이 다름.
    if (Platform.isAndroid) {
      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      String releaseVersion = androidInfo.version.release;
      final int dotIndex = releaseVersion.indexOf('.');

      if (dotIndex == -1) {
        androidVersion = int.parse(releaseVersion);
      } else {
        androidVersion = int.parse(releaseVersion.substring(0, dotIndex));
      }
      if (androidVersion < 13) {
        checkStatus = await Permission.storage.status;
      } else{
        checkStatus = await Permission.photos.status;
      }
    } else{
      checkStatus = await Permission.photos.status;
    }

    final String? editorType = ref.read(hairEditorPartTypeProvider);
    if (checkStatus.isDenied) {
      if(androidVersion<13){
        await [Permission.storage].request();
      } else{
        await [Permission.photos].request();
      }
      bool isPhotoAccepted = androidVersion<13 ? await Permission.storage.isGranted : await Permission.photos.isGranted;
      if (!isPhotoAccepted) {
        if (context.mounted) showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
        return;
      }
    } else if (checkStatus.isPermanentlyDenied) {
      if (context.mounted) showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
      return;
    }
    if(editorType==BANG_EDITOR){
      if(context.mounted) context.push(AlbumScreen.routeName);
    } else if(editorType==MEN_EDITOR){
      routeAlbumScreen(screenH);
    }
  }

  void routeAlbumScreen(double screenH) async {
    SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
    await pref.reload();

    final String? date = pref.getString(EDITOR_DIALOG_DATE_KEY);
    final String language = pref.getString(LANGUAGE_CODE_KEY) ?? ENGLISH;

    final tmpHeight = screenH * 0.55;
    final dialogHeight = GUIDE_DIALOG_MAX_HEIGHT < tmpHeight ? GUIDE_DIALOG_MAX_HEIGHT : tmpHeight;

    if (date == null) {
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return EditorGuideDialog(height: dialogHeight, language: language);
          },
        );
      }
    } else {
      DateTime now = DateTime.now();
      DateTime saved = DateTime.parse(date);
      if (now.difference(saved).inDays > 7 && context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return EditorGuideDialog(height: dialogHeight, language: language);
          },
        );
      } else {
        context.push(AlbumScreen.routeName);
      }
    }
  }

  void selectCameraPhoto(BuildContext context, double screenW) {
    final ImagePicker picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22.0),
      ),
      builder: (BuildContext context) {
        return SizedBox(
          height: 34 + 68 * 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () async {
                  var checkStatus = await Permission.camera.status;
                  logButtonClick('EditorScreenCameraButton');

                  if (checkStatus.isDenied) {
                    await [Permission.camera].request();
                    bool isCameraAccepted = await Permission.camera.isGranted;
                    if (isCameraAccepted) {
                      if (context.mounted) moveCameraPage(context);
                    } else {
                      if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
                    }
                  } else if (checkStatus.isPermanentlyDenied) {
                    if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
                  } else {
                    if (context.mounted) moveCameraPage(context);
                  }
                },
                child: CustomTextButton(
                  buttonName: Intl.message('takePhotoButton'),
                  buttonColor: PRIMARY_BLUE,
                  fontSize: 17.0,
                  width: screenW - 44,
                  height: 68.0,
                  fontColor: Colors.white,
                ),
              ),
              const SizedBox(height: 10.0),
              GestureDetector(
                onTap: () async {
                  /// 앨범접근권한 확인
                  logButtonClick('EditorScreenPhotoButton');

                  /// Android 13 이하에서는 권한 확인이 필요 없음. Android version check
                  if (Platform.isAndroid) {
                    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
                    final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
                    String releaseVersion = androidInfo.version.release;
                    final int dotIndex = releaseVersion.indexOf('.');
                    int androidVersion = 13;

                    if (dotIndex == -1) {
                      androidVersion = int.parse(releaseVersion);
                    } else {
                      androidVersion = int.parse(releaseVersion.substring(0, dotIndex));
                    }
                    if (androidVersion < 13) {
                      moveCropPage(picker);
                      return;
                    }
                  }

                  var checkStatus = await Permission.photos.status;
                  if (checkStatus.isDenied) {
                    await [Permission.photos].request();
                    bool isPhotoAccepted = await Permission.photos.isGranted;
                    if (!isPhotoAccepted) {
                      if (context.mounted) showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
                    } else {
                      moveCropPage(picker);
                    }
                  } else if (checkStatus.isPermanentlyDenied) {
                    if (context.mounted) showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
                  } else {
                    moveCropPage(picker);
                  }
                },
                child: CustomTextButton(
                  buttonName: Intl.message('openAlbumButton'),
                  buttonColor: LIGHT_GREY,
                  fontSize: 17.0,
                  width: screenW - 44,
                  height: 68.0,
                  fontColor: Colors.black,
                  rightIconColor: Colors.black,
                ),
              ),
              const SizedBox(height: 24.0),
            ],
          ),
        );
      },
    );
  }

  void moveCropPage(ImagePicker picker) async {
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null && context.mounted) {
        context.pop();
        context.push(Uri(path: '/image_crop', queryParameters: {'image_path': image.path}).toString());
      }
    } catch (e) {
      if (context.mounted) showErrorDialog(context, Intl.message('errorMsgImageLoading'));
    }
  }

  void moveCameraPage(BuildContext context) {
    context.pop();
    context.push('/camera/$CAMERA_TYPE_EDITOR');
  }
}

class EditorAnimationCard extends StatefulWidget {
  final String beforeImgUrl;
  final String afterImgUrl;
  final String title;
  final String description;
  final bool? notLaunch;

  const EditorAnimationCard({
    required this.beforeImgUrl,
    required this.afterImgUrl,
    required this.title,
    required this.description,
    this.notLaunch,
    Key? key,
  }) : super(key: key);

  @override
  State<EditorAnimationCard> createState() => _EditorAnimationCardState();
}

class _EditorAnimationCardState extends State<EditorAnimationCard> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(seconds: 2),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.ease,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return SizedBox(
      width: screenW,
      height: screenW,
      child: Stack(
        children: [
          SizedBox(
            width: screenW,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22.0),
              child: Image.asset(
                widget.beforeImgUrl,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
          SizedBox(
            width: screenW,
            child: FadeTransition(
              opacity: _animation,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22.0),
                child: Image.asset(
                  width: screenW,
                  height: screenW,
                  widget.afterImgUrl,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 24.0,
            right: 24.0,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 24.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        widget.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                          fontSize: 13.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24.0),
              ],
            ),
          ),
          if (widget.notLaunch == true)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22.0),
                color: Colors.black.withOpacity(0.5),
              ),
              child: Center(
                child: Text(
                  Intl.message('editorSelectorCloseButton'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: MID_GREY,
                    fontSize: 24.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CompletePhotoButton extends StatelessWidget {
  const _CompletePhotoButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;

    return Container(
      width: screenW,
      height: 49.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: PRIMARY_BLUE,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                Intl.message('getAIImageFromEditorSelect'),
                style: const TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_right,
              color: Colors.black,
              size: 20.0,
            ),
          ],
        ),
      ),
    );
  }
}
