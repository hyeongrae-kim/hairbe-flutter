import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/presentation/editor/gender.dart';
import 'package:hairbe_front/presentation/photo/album_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

class EditorSelectScreen extends StatelessWidget {
  static String get routeName => '/editor_select';

  const EditorSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _backgroundImg(),
          _header(context),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _editorPayServiceButton(context),
                  const SizedBox(height: 10.0),
                  _editorFreeServiceButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;
    return Container(
      width: double.infinity,
      height: appbarSize,
      margin: EdgeInsets.only(top: topPadding),
      color: null,
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              context.pop();
            },
            icon: const Icon(
              Icons.close,
              size: 24.0,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _backgroundImg() {
    // const String assetImgPath = 'asset/img/home_editor1-1.png';
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.yellow,
    );
  }

  Widget _editorPayServiceButton(BuildContext context) {
    return HbResponsiveButton(
      onTap: () {
        // _showSelectGenderBottomSheet(context);
        CameraAndPhotoUtils.processAlbumPermission(
          context: context,
          version: 14,
          inDialog: false,
          onSuccess: () {
            if(context.mounted) context.push(AlbumScreen.routeName);
          },
        );
      },
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: HbColor.primaryGradientColor,
      ),
      buttonText: '다양한 헤어스타일 체험하기',
      buttonTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 15.0,
        fontWeight: FontWeight.w500,
      ),
      btnSize: HbSize.btnL.size,
    );
  }

  Widget _editorFreeServiceButton() {
    const double marginSize = 2.0;

    return SizedBox(
      width: double.infinity,
      child: Container(
        margin: const EdgeInsets.all(marginSize),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: HbRound.getInnerBoxBorderRadius(marginSize, HbRound.xl),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 20.0),
          child: Text(
            '오늘의 무료 스타일 체험하기',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.0,
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  void _showSelectGenderBottomSheet(BuildContext context) {
    const String title = '성별을 선택해주세요.';
    const String subTitle = '선택된 성별로, 두장의 헤어스타일이 생성됩니다.';
    const String buttonText = '사진 선택하러 가기';
    Gender? gender = Gender.women;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(topLeft: HbRound.radiusXl, topRight: HbRound.radiusXl),
            color: Colors.white,
          ),
          width: double.infinity,
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    title,
                    style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5.0),
                  const Text(
                    subTitle,
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  Transform.translate(
                    offset: const Offset(-8, 0),
                    child: Radio(
                      value: Gender.women,
                      groupValue: gender,
                      onChanged: (value) {},
                      visualDensity: const VisualDensity(
                        horizontal: VisualDensity.minimumDensity,
                        vertical: VisualDensity.minimumDensity,
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(-8, 0),
                    child: Radio(
                      value: Gender.man,
                      groupValue: gender,
                      onChanged: (value) {},
                      visualDensity: const VisualDensity(
                        horizontal: VisualDensity.minimumDensity,
                        vertical: VisualDensity.minimumDensity,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  Container(
                    decoration: BoxDecoration(
                      color: HbColor.primaryColor,
                      borderRadius: HbRound.borderRadiusL,
                    ),
                    width: double.infinity,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 15.0),
                      child: Text(
                        buttonText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
