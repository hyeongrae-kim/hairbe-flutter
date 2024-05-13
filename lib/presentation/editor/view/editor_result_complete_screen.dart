import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_state.dart';
import 'package:hairbe_front/presentation/editor/view/editor_init_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_photo_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

class EditorResultCompleteScreen extends ConsumerWidget {
  const EditorResultCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EditorResultState editorResultState = ref.watch(editorResultProvider);

    const String freeBtnText = '다양한 스타일 체험해보기';
    const String paidBtnText = '다른 이미지로 스타일 생성하기';

    final Size imgSize = editorResultState.imgSize;
    final double imgWidth = imgSize.width;
    final double imgHeight = imgSize.height;
    final double screenW = MediaQuery.sizeOf(context).width;
    final double gridElementW = (screenW - 40 - 5) / 2; // horizontal pad 40, gridview pad 5
    final double gridElementH = imgHeight * (gridElementW / imgWidth) + 5 + 30; // sized box 5, text 30
    final double gridElementRatio = gridElementW / gridElementH;
    final safePadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Stack(
        children: [
          Positioned.fill(
            child: _body(
              hasResult: editorResultState.hasResult,
              resultImages: editorResultState.resultImages,
              previewNames: editorResultState.freePreviewNames,
              originImgPath: editorResultState.originImgPath,
              gridElementRatio: gridElementRatio,
              context: context,
            ),
          ),
          Positioned(
            bottom: safePadding + 10,
            left: 20,
            right: 20,
            child: HbResponsiveButton(
              onTap: () {
                if(!editorResultState.fromRecord){
                  final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
                  for (var i = length; i > 0; i--) {
                    String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
                    if (routeName != '/') {
                      context.pop();
                    } else {
                      break;
                    }
                  }
                  context.push(EditorInitScreen.routeName);
                } else {
                  context.push(EditorInitScreen.routeName);
                }
              },
              buttonText: editorResultState.freeGeneration ? freeBtnText : paidBtnText,
              buttonTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 15.0,
                fontWeight: FontWeight.w500,
              ),
              btnSize: HbSize.btnL.size,
              gradient: LinearGradient(colors: HbColor.primaryGradientColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;
    return SizedBox(
      width: double.infinity,
      height: appbarSize + topPadding,
    );
  }

  Widget _body({
    required bool hasResult,
    required List<EditorRequestResultModel> resultImages,
    required List<String> previewNames,
    required String originImgPath,
    required double gridElementRatio,
    required BuildContext context,
  }) {
    final screenW = MediaQuery.sizeOf(context).width;
    final int itemCount = hasResult
        ? previewNames.isEmpty
        ? resultImages.length
        : resultImages.length + previewNames.length
        : 8;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _header(context),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 10.0),
        ),
        SliverToBoxAdapter(
            child: GridView.builder(
                padding: EdgeInsets.zero,
                physics: const ClampingScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                  childAspectRatio: gridElementRatio,
                ),
                itemCount: itemCount,
                itemBuilder: (BuildContext context, int index) {
                  final double iconSize = (screenW - 40 - 5) / 2 / 5.5;
                  if (hasResult) {
                    if (index < resultImages.length) {
                      return _resultImg(
                        imgPath: resultImages[index].imgUrl,
                        hairStyleName: resultImages[index].displayName,
                        iconSize: iconSize,
                        index: index,
                      );
                    } else {
                      return _previewImage(
                        imgPath: resultImages[0].imgUrl,
                        hairStyleName: previewNames[index - resultImages.length],
                        iconSize: iconSize,
                      );
                    }
                  } else {
                    return _mockImg(
                      imgPath: originImgPath,
                      hairStyleName: '생성중입니다',
                      iconSize: iconSize,
                    );
                  }
                })),
      ],
    );
  }

  Widget _mockImg({
    required String imgPath,
    required String hairStyleName,
    required double iconSize,
  }) {
    return Consumer(builder: (context, ref, _) {
      final imageWidth = ref.read(editorResultProvider).imgSize.width;
      final imageHeight = ref.read(editorResultProvider).imgSize.height;
      final widgetWidth = (MediaQuery.sizeOf(context).width - 40 - 5) / 2;
      final ratio = widgetWidth / imageWidth;
      final widgetHeight = imageHeight * ratio;

      return Column(
        children: [
          ClipRRect(
            borderRadius: HbRound.borderRadiusM,
            child: Image.file(
              File(imgPath),
              fit: BoxFit.fitWidth,
              width: widgetWidth,
              height: widgetHeight,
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
              ))
        ],
      );
    });
  }

  Widget _previewImage({
    required String imgPath,
    required String hairStyleName,
    required double iconSize,
  }) {
    return Consumer(builder: (context, ref, _) {
      final imageWidth = ref.read(editorResultProvider).imgSize.width;
      final imageHeight = ref.read(editorResultProvider).imgSize.height;
      final widgetWidth = (MediaQuery.sizeOf(context).width - 40 - 5) / 2;
      final ratio = widgetWidth / imageWidth;
      final widgetHeight = imageHeight * ratio;

      return Column(
        children: [
          SizedBox(
              width: widgetWidth,
              height: widgetHeight,
              child: Stack(children: [
                ClipRRect(
                    borderRadius: HbRound.borderRadiusM,
                    child: CachedNetworkImage(
                        width: widgetWidth,
                        height: widgetHeight,
                        imageUrl: imgPath,
                        placeholder: (context, url) {
                          return HbSkeletonWidget(
                            animate: true,
                            width: widgetWidth,
                            height: widgetHeight,
                            radius: HbRound.m,
                          );
                        },
                        errorWidget: (context, url, error) {
                          return Container(
                              width: widgetWidth,
                              height: widgetHeight,
                              decoration: BoxDecoration(
                                borderRadius: HbRound.borderRadiusM,
                                color: Colors.black,
                              ),
                              child: const Center(
                                  child: Text(
                                    '이미지를 불러올 수 없습니다.',
                                    style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w400, color: Colors.white),
                                  )));
                        },
                        imageBuilder: (context, imageProvider) {
                          return Image(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          );
                        })),
                Positioned.fill(
                    child: ClipRRect(
                        borderRadius: HbRound.borderRadiusM,
                        child: BackdropFilter(
                          filter: ImageFilter.blur(
                            sigmaX: 10,
                            sigmaY: 10,
                          ),
                          child: Container(color: Colors.transparent),
                        )))
              ])),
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
              ))
        ],
      );
    });
  }

  Widget _resultImg({
    required String imgPath,
    required String hairStyleName,
    required double iconSize,
    required int index,
  }) {
    return Consumer(builder: (context, ref, _) {
      final imageWidth = ref.read(editorResultProvider).imgSize.width;
      final imageHeight = ref.read(editorResultProvider).imgSize.height;
      final widgetWidth = (MediaQuery.sizeOf(context).width - 40 - 5) / 2;
      final ratio = widgetWidth / imageWidth;
      final widgetHeight = imageHeight * ratio;

      return Column(
        children: [
          Expanded(
              child: ClipRRect(
                  borderRadius: HbRound.borderRadiusM,
                  child: CachedNetworkImage(
                    width: widgetWidth,
                    height: widgetHeight,
                    imageUrl: imgPath,
                    placeholder: (context, url) {
                      return HbSkeletonWidget(
                        animate: true,
                        width: widgetWidth,
                        height: widgetHeight,
                        radius: HbRound.m,
                      );
                    },
                    errorWidget: (context, url, error) {
                      return Container(
                        width: widgetWidth,
                        height: widgetHeight,
                        decoration: BoxDecoration(
                          borderRadius: HbRound.borderRadiusM,
                          color: Colors.black,
                        ),
                        child: const Center(
                          child: Text(
                            '이미지를 불러올 수 없습니다.',
                            style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w400, color: Colors.white),
                          ),
                        ),
                      );
                    },
                    imageBuilder: (context, imageProvider) {
                      return GestureDetector(
                          onTap: () {
                            ref.read(editorResultProvider.notifier).setSelectedIndex(index);
                            context.push(EditorResultPhotoScreen.routeName);
                          },
                          child: Stack(children: [
                            Positioned.fill(child: Image(image: imageProvider, fit: BoxFit.cover)),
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
                                        ))))
                          ]));
                    },
                  ))),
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
              )),
        ],
      );
    });
  }
}
