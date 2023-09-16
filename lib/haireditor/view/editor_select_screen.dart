import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/haireditor/view/edit_result_screen.dart';
import 'package:hairbe_front/haireditor/view/image_crop_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/const/colors.dart';

class EditorSelectScreen extends StatelessWidget {
  const EditorSelectScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    return DefaultLayout(
      appbar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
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
            const SizedBox(height: 10.0),
            GestureDetector(
              onTap: () async {
                final SharedPreferences prefs = await SharedPreferences.getInstance();
                final tempDir = await getTemporaryDirectory();
                String imgPath = '${tempDir.path}/EditorImages';

                String? imgName = prefs.getString('image_name');
                File beforeImg = File('$imgPath//${imgName}_cannyImg.png');
                if(imgName!=null && beforeImg.existsSync()){

                  if (context.mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return EditResultScreen(beforeImg: beforeImg);
                        },
                      ),
                    );
                  }
                } else{
                  if(context.mounted) selectCameraPhoto(context, screenW);
                }
              },
              child: const EditorAnimationCard(
                beforeImgUrl: 'asset/img/bang_editor1.png',
                afterImgUrl: 'asset/img/bang_editor2.png',
                title: 'AI 앞머리 생성하기',
                description: '풀뱅? 사이드뱅? 나에게는 어떤 앞머리가 어울릴지 헤어비의 AI 앞머리 스타일링을 통해 확인해보세요!',
              ),
            ),
            const SizedBox(height: 24.0),
            const EditorAnimationCard(
              beforeImgUrl: 'asset/img/length_editor1.png',
              afterImgUrl: 'asset/img/length_editor2.png',
              title: 'AI 기장 조절하기',
              description: '날씨가 더운데 머리를 단발로 자르는게 좋을까? 기장을 유지하는게 좋을까? 헤어비의 AI 스타일링을 통해 확인하세요!',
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

  void selectCameraPhoto(BuildContext context, double screenW){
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
                  var checkStatus = await Permission.photos.status;
                  if (checkStatus.isDenied) {
                    await [Permission.photos].request();
                    bool isPhotoAccepted = await Permission.photos.isGranted;
                    if (!isPhotoAccepted) {
                      if (context.mounted) showPermissionDialog(context, '앨범 접근');
                    }
                  } else if (checkStatus.isPermanentlyDenied) {
                    if (context.mounted) showPermissionDialog(context, '앨범 접근');
                  }
                  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                  if (image != null) {
                    File imgFile = File(image.path);
                    var decodedImage = await decodeImageFromList(imgFile.readAsBytesSync());

                    double imgWidth = decodedImage.width.toDouble();
                    double imgHeight = decodedImage.height.toDouble();
                    if (context.mounted) {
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
                  } else {
                    return;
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
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: 300,
      child: Stack(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22.0),
              child: Image.asset(
                widget.beforeImgUrl,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: FadeTransition(
              opacity: _animation,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22.0),
                child: Image.asset(
                  widget.afterImgUrl,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 24.0,
            right: 16.0,
            left: 16.0,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${widget.title}\n',
                    style: const TextStyle(
                      fontFamily: 'Noto Sans',
                      fontWeight: FontWeight.w700,
                      fontSize: 24.0,
                      color: Colors.white,
                    ),
                  ),
                  const TextSpan(
                    text: '\n',
                    style: TextStyle(
                      fontFamily: 'Noto Sans',
                      fontWeight: FontWeight.w400,
                      fontSize: 3.0,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text: widget.description,
                    style: const TextStyle(
                      fontFamily: 'Noto Sans',
                      fontSize: 13.0,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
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
                  '9월 중 오픈',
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
