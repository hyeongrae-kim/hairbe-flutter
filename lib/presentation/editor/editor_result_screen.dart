import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/editor_result_photo_screen.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_state.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';

class EditorResultScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor_result_screen';

  const EditorResultScreen({super.key});

  @override
  ConsumerState<EditorResultScreen> createState() => _EditorResultScreenState();
}

class _EditorResultScreenState extends ConsumerState<EditorResultScreen> {
  @override
  Widget build(BuildContext context) {
    final editorResultState = ref.watch(editorResultProvider);
    return Scaffold(
      body: PopScope(
        canPop: false,
        child: Stack(
          children: [
            const ImagesGeneratingCompleteScreen(),
            if (!editorResultState.hasResult) _blurBackground(),
            if (!editorResultState.hasResult) const ImagesGeneratingLoadingScreen(),
          ],
        ),
      ),
    );
  }

  Widget _blurBackground() {
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 10,
          sigmaY: 10,
        ),
        child: Container(
          color: Colors.black.withOpacity(0.5),
        ),
      ),
    );
  }
}

class ImagesGeneratingLoadingScreen extends ConsumerWidget {
  const ImagesGeneratingLoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double imgWidth = MediaQuery.sizeOf(context).width / 1.5;
    final editorResultState = ref.watch(editorResultProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0, left: 20.0, right: 20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _header(context),
          Expanded(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(50.0),
                  child: ClipRRect(
                    borderRadius: HbRound.borderRadiusXl,
                    child: Image.file(
                      File(editorResultState.originImgPath),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 6,
                      sigmaY: 6,
                    ),
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                )
              ],
            ),
          ),
          const Text(
            '헤어 스타일을 생성하고 있어요...',
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 10.0),
              const Text(
                '화면에서 벗어나도\n이미지 생성은 중단되지 않아요!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10.0),
              Text(
                '대기순위: 10',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: HbColor.darkGrey,
                ),
              ),
              Text(
                '예상 완료시간: 100초',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: HbColor.darkGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 50.0),
          Column(
            children: [
              HbResponsiveButton(
                onTap: () {},
                buttonText: '🔔 생성 완료시 알림받기',
                buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
                btnSize: HbSize.btnS.size,
                color: HbColor.primaryColor,
                borderRadius: HbRound.borderRadiusM,
              ),
              const SizedBox(height: 10.0),
              HbResponsiveButton(
                onTap: () {
                  final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
                  for (var i = length; i > 0; i--) {
                    String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
                    if (routeName != '/') {
                      context.pop();
                    } else {
                      break;
                    }
                  }
                },
                buttonText: '닫기',
                buttonTextStyle: HbTypos.btnTextStyleS,
                btnSize: HbSize.btnS.size,
                color: HbColor.darkGrey,
                borderRadius: HbRound.borderRadiusM,
              ),
              const SizedBox(height: 20.0),
            ],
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // IconButton(
          //   onPressed: () {
          //     /// Todo: go home
          //     context.pop();
          //   },
          //   icon: const Icon(
          //     Icons.close,
          //     size: 24.0,
          //     color: Colors.white,
          //   ),
          // ),
        ],
      ),
    );
  }
}

class ImagesGeneratingCompleteScreen extends ConsumerWidget {
  const ImagesGeneratingCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EditorResultState editorResultState = ref.watch(editorResultProvider);

    const String freeBtnText = '다양한 스타일 체험해보기';
    const String paidBtnText = '다른 이미지로 스타일 생성하기';

    final double imgRatio = editorResultState.imgRatio;
    final double screenW = MediaQuery.sizeOf(context).width;
    final double gridElementW = (screenW - 40 - 5) / 2; // horizontal pad 40, gridview pad 5
    final double imgHeight = gridElementW / imgRatio;
    final double gridElementH = imgHeight + 5 + 30; // sized box 5, text 30
    final double gridElementRatio = gridElementW / gridElementH;

    if (editorResultState.resultImages == null) {
      return const ErrorScreen(errorText: '서버에서 이미지를 받아오는데 실패하였습니다.');
    }

    return SafeArea(
      top: false,
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            _header(context),
            const SizedBox(height: 10.0),
            Expanded(
              child: _body(
                hasResult: editorResultState.hasResult,
                resultImages: editorResultState.resultImages!,
                originImgPath: editorResultState.originImgPath,
                gridElementRatio: gridElementRatio,
              ),
            ),
            const SizedBox(height: 10.0),
            HbResponsiveButton(
              onTap: () {},
              buttonText: editorResultState.freeGeneration ? freeBtnText : paidBtnText,
              buttonTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 15.0,
                fontWeight: FontWeight.w500,
              ),
              btnSize: HbSize.btnL.size,
              gradient: LinearGradient(colors: HbColor.primaryGradientColor),
            ),
            const SizedBox(height: 10.0),
          ],
        ),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
              for (var i = length; i > 0; i--) {
                String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
                if (routeName != '/') {
                  context.pop();
                } else {
                  break;
                }
              }
            },
            icon: const Icon(
              Icons.home_filled,
              size: 24.0,
              color: Colors.black,
            ),
          ),
          TextButton(
            onPressed: () {
              /// Todo: save all
            },
            child: const Text(
              '전체 저장',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body({
    required bool hasResult,
    required List<EditorRequestResultModel> resultImages,
    required String originImgPath,
    required double gridElementRatio,
  }) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const ClampingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 5,
        crossAxisSpacing: 5,
        childAspectRatio: gridElementRatio,
      ),
      itemCount: hasResult ? resultImages.length : 8,
      itemBuilder: (BuildContext context, int index) {
        final double iconSize = (MediaQuery.sizeOf(context).width - 40 - 5) / 2 / 5.5;
        if (hasResult) {
          return _resultImg(
            imgPath: resultImages[index].imgUrl,
            hairStyleName: resultImages[index].displayName,
            iconSize: iconSize,
            context: context,
          );
        } else {
          return _mockImg(
            imgPath: originImgPath,
            hairStyleName: '생성중입니다',
            iconSize: iconSize,
            context: context,
          );
        }
      },
    );
  }

  Widget _mockImg({
    required String imgPath,
    required String hairStyleName,
    required double iconSize,
    required BuildContext context,
  }) {
    return Column(
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: HbRound.borderRadiusM,
              child: Image.file(
                File(imgPath),
                fit: BoxFit.fitWidth,
              ),
            ),
            Positioned(
              bottom: 0.0,
              right: 0.0,
              child: Container(
                width: iconSize,
                height: iconSize,
                margin: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(iconSize / 4),
                  child: SvgPicture.asset(
                    'asset/icons/custom_zoom.svg',
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5.0),
        SizedBox(
          width: double.infinity,
          height: 30.0,
          child: Text(
            hairStyleName,
            style: const TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }

  Widget _resultImg({
    required String imgPath,
    required String hairStyleName,
    required double iconSize,
    required BuildContext context,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            context.push(EditorResultPhotoScreen.routeName);
          },
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: HbRound.borderRadiusM,
                child: Image.network(
                  imgPath,
                  fit: BoxFit.fitWidth,
                ),
              ),
              Positioned(
                bottom: 0.0,
                right: 0.0,
                child: Container(
                  width: iconSize,
                  height: iconSize,
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(iconSize / 4),
                    child: SvgPicture.asset(
                      'asset/icons/custom_zoom.svg',
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5.0),
        SizedBox(
          width: double.infinity,
          height: 30.0,
          child: Text(
            hairStyleName,
            style: const TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }
}
