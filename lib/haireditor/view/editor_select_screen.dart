import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:hairbe_front/haireditor/view/edit_result_screen.dart';
import 'package:hairbe_front/haireditor/view/image_crop_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/const/colors.dart';
import '../component/image_generating_dialog.dart';
import '../utills/check_editor_state.dart';

class EditorSelectScreen extends ConsumerStatefulWidget {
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
    final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);
    final SharedPreferences? pref = ref.watch(prefProvider);
    final String? tempDirPath = ref.watch(tempDirPathProvider);
    final String? appDirPath = ref.watch(appDirPathProvider);

    return DefaultLayout(
      appbar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'AI 헤어 스타일 체험',
          style: TextStyle(
            fontSize: 17.0,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_outlined,
            color: Colors.black,
          ),
        ),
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
                      logButtonClick('CheckResultImageButton');
                      if (pref == null || tempDirPath == null || appDirPath == null) {
                        showErrorDialog(context, '저장공간 접근 권한을\n허용해야 합니다.');
                      } else {
                        String imgPath = '$tempDirPath/EditorImages';
                        String? imgName = pref.getString('image_name');
                        bool? updated = pref.getBool('image_updated');
                        File beforeImg = File('$imgPath/${imgName}_cannyImg.png');
                        if (imgName != null && beforeImg.existsSync() && (updated != null && updated)) {
                          if (context.mounted) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) {
                                  return const EditResultScreen();
                                },
                              ),
                            );
                          }
                        } else {
                          String? imgName = pref.getString('image_name');
                          bool? updated = pref.getBool('image_updated');
                          String? part = pref.getString('part');
                          if (imgName != null) pref.remove('image_name');
                          if (updated != null) pref.remove('image_updated');
                          if (part != null) pref.remove('part');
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
                if (pref == null || tempDirPath == null || appDirPath == null) {
                  showErrorDialog(context, '저장공간 접근 권한을\n허용해야 합니다.');
                } else {
                  if (context.mounted) {
                    if (hairEditorState == HairEditorState.loading) {
                      showImageGeneratingDialog(context);
                      return;
                    }
                    selectCameraPhoto(context, screenW);
                  }
                }
              },
              child: const EditorAnimationCard(
                beforeImgUrl: 'asset/img/home_editor1-1.png',
                afterImgUrl: 'asset/img/home_editor1-2.png',
                title: 'AI 앞머리 생성하기',
                description: '풀뱅? 사이드뱅? 나에게는 어떤 앞머리가 어울릴지 헤어비의 AI 앞머리 스타일링을 통해 확인해보세요!',
              ),
            ),
            const SizedBox(height: 24.0),
            const EditorAnimationCard(
              beforeImgUrl: 'asset/img/home_editor2-1.png',
              afterImgUrl: 'asset/img/home_editor2-2.png',
              title: 'AI 기장 조절하기',
              description: '나는 단발이 어울릴까, 장발이 어울릴까? 헤어비의 AI 스타일링을 통해 확인하세요!',
              notLaunch: true,
            ),
            const SizedBox(height: 36.0),
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Coming Soon',
                  style: TextStyle(
                    fontSize: 24.0,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 16.0),
                Text(
                  '레이어드, 펌, 염색 등 다양한 스타일 체험을\n준비중에 있어요!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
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
                      if (context.mounted) showPermissionDialog(context, '사진 촬영');
                    }
                  } else if (checkStatus.isPermanentlyDenied) {
                    if (context.mounted) showPermissionDialog(context, '사진 촬영');
                  } else {
                    if (context.mounted) moveCameraPage(context);
                  }
                },
                child: CustomTextButton(
                  buttonName: '사진 촬영하러 가기',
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

                  /// Android 13 이하에서는 권한 확인이 필요 없음.
                  if (Platform.isAndroid) {
                    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
                    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
                    int androidVersion = int.parse(androidInfo.version.release);
                    if(androidVersion<13){
                      moveCropPage(picker);
                      return;
                    }
                  }

                  var checkStatus = await Permission.photos.status;
                  if (checkStatus.isDenied) {
                    await [Permission.photos].request();
                    bool isPhotoAccepted = await Permission.photos.isGranted;
                    if (!isPhotoAccepted) {
                      if (context.mounted) showPermissionDialog(context, '앨범 접근');
                    } else {
                      moveCropPage(picker);
                    }
                  } else if (checkStatus.isPermanentlyDenied) {
                    if (context.mounted) showPermissionDialog(context, '앨범 접근');
                  } else {
                    moveCropPage(picker);
                  }
                },
                child: CustomTextButton(
                  buttonName: '앨범에서 사진 가져오기',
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
    try{
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        File imgFile = File(image.path);
        if(context.mounted){
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return ImageCropScreen(
                  imgFile: imgFile,
                );
              },
            ),
          );
        }
      } else{
        return;
      }
    } catch(e){
      if(context.mounted) showErrorDialog(context, '이미지 불러오기를 실패하였습니다.');
    }
  }

  void moveCameraPage(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const CameraScreen(isEditorCamera: true);
        },
      ),
    );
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
                    Text(
                      widget.title,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 24.0,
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
              child: const Center(
                child: Text(
                  '10월 중 오픈',
                  style: TextStyle(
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

class EditorCard extends StatelessWidget {
  const EditorCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 300.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.0),
        color: DARK_GREY,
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
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '⚡️ 도착한 헤어 스타일 체험 기록이 있어요!',
              style: TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
            Icon(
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
