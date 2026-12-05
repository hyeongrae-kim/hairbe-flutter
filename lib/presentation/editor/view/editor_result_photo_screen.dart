import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:app_settings/app_settings.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/util/camera_and_photo_utils.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_result_provider.dart';
import 'package:hairbe_front/presentation/ui/calculate_widget_size_util.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_one_btn_dialog.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';

class EditorResultPhotoScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor_result_photo';

  const EditorResultPhotoScreen({super.key});

  @override
  ConsumerState<EditorResultPhotoScreen> createState() => _EditorResultPhotoScreenState();
}

class _EditorResultPhotoScreenState extends ConsumerState<EditorResultPhotoScreen> with SingleTickerProviderStateMixin {
  late TabController _controller;
  Timer? _throttle;
  bool contrastImage = false;

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: ref.read(editorResultProvider).resultImages!.length, vsync: this);
    _controller.animateTo(ref.read(editorResultProvider).selectedImageIndex);
    _controller.addListener(tabListener);
  }

  @override
  void dispose() {
    _controller.removeListener(tabListener);
    _throttle?.cancel();
    super.dispose();
  }

  void tabListener() {
    ref.read(editorResultProvider.notifier).setSelectedIndex(_controller.index);
    GlobalKey key = ref.read(editorResultProvider).globalKeys[_controller.index];
    Future.microtask(() {
      Scrollable.ensureVisible(key.currentContext!, alignment: 0.5, duration: const Duration(milliseconds: 350));
    });
  }

  @override
  Widget build(BuildContext context) {
    final editorResultState = ref.watch(editorResultProvider);
    final int currentIndex = editorResultState.selectedImageIndex;

    double imageListTextMaxW = 75;
    double imageListTextMaxH = 0;
    for (final image in editorResultState.resultImages) {
      Size size = CalculateWidgetSizeUtil.calOneLineTextSize(text: image.displayName, style: HbTypos.photoDisplayNameTextStyle);
      imageListTextMaxW = max(imageListTextMaxW, size.width);
      imageListTextMaxH = max(imageListTextMaxH, size.height);
    }

    final double imageListWidth = imageListTextMaxW;
    final double imageListHeight = imageListWidth * 4 / 3;

    return Scaffold(
        backgroundColor: Colors.black,
        appBar: _appBar(),
        body: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _image(),
                  const SizedBox(height: 20.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        editorResultState.resultImages[currentIndex].displayName,
                        style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: SizedBox(
                  height: imageListHeight + 20 + imageListTextMaxH, // image Height + Spacer Height + Text Height
                  child: _imageList(imageListWidth, imageListHeight),
                ),
              ),
            ),
          ],
        ));
  }

  AppBar _appBar() {
    return AppBar(
        backgroundColor: Colors.black,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Icon(
            Icons.close,
            size: HbSize.appBarIcon.size,
            color: Colors.white,
          ),
        ),
        actions: [
          GestureDetector(
              onTap: () {
                if (_throttle?.isActive ?? false) {
                  return;
                }
                savePhoto();
                _throttle = Timer(const Duration(milliseconds: 3000), () {
                  _throttle?.cancel();
                  _throttle == null;
                });
              },
              child: const Padding(
                  padding: EdgeInsets.only(right: 16.0), // leadingWidth: 56, leading Icon Size: 24.0
                  child: Icon(
                    Icons.save_alt_rounded,
                    size: 24.0,
                    color: Colors.white,
                  )))
        ]);
  }

  Widget _image() {
    final imageW = MediaQuery.sizeOf(context).width;
    final imageH = imageW * 4 / 3;
    final editorResultState = ref.watch(editorResultProvider);
    final originalImgRatio = editorResultState.imgSize.width / editorResultState.imgSize.height;
    final bool isFitWidth = originalImgRatio > 3 / 4;

    List<EditorRequestResultModel> images = editorResultState.resultImages;
    String originalImagePath = editorResultState.originImgPath;
    String originalImageUrl = editorResultState.originImgUrl;

    return Container(
      width: imageW,
      height: imageH,
      color: const Color(0xFF101010),
      child: Stack(
        alignment: Alignment.center,
        children: [
          TabBarView(
            controller: _controller,
            children: List.generate(
              images.length,
              (index) {
                if (contrastImage && !File(originalImagePath).existsSync()) {
                  return CachedNetworkImage(
                    fit: isFitWidth ? BoxFit.fitWidth : BoxFit.fitHeight,
                    imageUrl: originalImageUrl,
                    errorWidget: (context, url, error) {
                      return Container(
                        width: imageW,
                        height: imageH,
                        decoration: BoxDecoration(borderRadius: HbRound.borderRadiusM, color: Colors.black),
                        child: const Center(
                          child: Text('원본 이미지를 찾을 수 없습니다', style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w400, color: Colors.white)),
                        ),
                      );
                    },
                  );
                } else if (contrastImage && File(originalImagePath).existsSync()) {
                  return Image.file(
                    File(originalImagePath),
                    fit: isFitWidth ? BoxFit.fitWidth : BoxFit.fitHeight,
                  );
                } else {
                  return CachedNetworkImage(
                    fit: isFitWidth ? BoxFit.fitWidth : BoxFit.fitHeight,
                    imageUrl: images[index].imgUrl,
                    placeholder: (context, url) {
                      return HbSkeletonWidget(animate: true, width: imageW, height: imageH, radius: HbRound.m);
                    },
                    errorWidget: (context, url, error) {
                      return Container(
                        width: imageW,
                        height: imageH,
                        decoration: BoxDecoration(borderRadius: HbRound.borderRadiusM, color: Colors.black),
                        child: const Center(
                          child: Text('이미지를 찾을 수 없습니다', style: TextStyle(fontSize: 17.0, fontWeight: FontWeight.w400, color: Colors.white)),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Listener(
                onPointerDown: (_) {
                  setState(() {
                    contrastImage = true;
                  });
                },
                onPointerUp: (_) {
                  setState(() {
                    contrastImage = false;
                  });
                },
                child: _contrastIcon(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contrastIcon() {
    return Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: HbRound.borderRadiusM,
        ),
        child: Padding(
            padding: const EdgeInsets.only(top: 5.0, bottom: 5.0, left: 7.0, right: 7.0),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: SvgPicture.asset(
                  'asset/icons/contrast_icon.svg',
                  fit: BoxFit.fitWidth,
                ),
              ),
              const Text('원본대조',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.0,
                    fontWeight: FontWeight.w400,
                  ))
            ])));
  }

  Widget _imageList(double imageW, double imageH) {
    final editorResultState = ref.watch(editorResultProvider);
    List<EditorRequestResultModel> images = editorResultState.resultImages;
    List<GlobalKey> keys = editorResultState.globalKeys;

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: images.length,
      itemBuilder: (context, index) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: HbRound.borderRadiusM,
              child: CachedNetworkImage(
                width: imageW,
                height: imageH,
                fit: BoxFit.cover,
                imageUrl: images[index].imgUrl,
                placeholder: (context, _) {
                  return HbSkeletonWidget(animate: true, width: imageW, height: imageH, radius: HbRound.m);
                },
                errorWidget: (context, url, error) {
                  return Container(
                    width: imageW,
                    height: imageH,
                    decoration: BoxDecoration(borderRadius: HbRound.borderRadiusM, color: Colors.white),
                    child: const Center(
                      child: Text(
                        '이미지 로드 실패',
                        style: TextStyle(fontSize: 8.0, fontWeight: FontWeight.w400, color: Colors.black),
                      ),
                    ),
                  );
                },
                imageBuilder: (context, imageProvider) {
                  return GestureDetector(
                    key: keys[index],
                    onTap: () {
                      ref.read(editorResultProvider.notifier).setSelectedIndex(index);
                      _controller.animateTo(index);
                      Scrollable.ensureVisible(keys[index].currentContext!, alignment: 0.5, duration: const Duration(milliseconds: 350));
                    },
                    child: Image(image: imageProvider, fit: BoxFit.cover, width: imageW, height: imageH),
                  );
                },
              ),
            ),
            const SizedBox(height: 10.0),
            Text(
              images[index].displayName,
              style: HbTypos.photoDisplayNameTextStyle.copyWith(color: Colors.white),
              textAlign: TextAlign.left,
            ),
          ],
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(width: 10.0);
      },
    );
  }

  Future<void> savePhoto() async {
    final cameraAndPhotoUtils = ref.read(cameraAndPhotoUtilsProvider);
    final bool permission = await cameraAndPhotoUtils.processAlbumPermission();
    if (permission) {
      final result = await ref.read(editorResultProvider.notifier).saveSingleImage();
      if (mounted) {
        if (result) {
          showDialog(
              context: context,
              builder: (context) {
                return HbOneBtnDialog(guide: '이미지 저장에 성공하였습니다', btnText: '확인', onBtnTap: () => context.pop());
              });
        } else {
          showDialog(
              context: context,
              builder: (context) {
                return const HbErrorDialog(errorType: '저장 실패', errorText: '이미지 저장에 실패하였습니다');
              });
        }
      }
    } else {
      if (mounted) {
        showDialog(
            context: context,
            builder: (context) {
              return HbPermissionDialog(
                purpose: '헤어비 서비스를 사용하기 위해서\n앨범 권한을 전체 허용해주세요.',
                openSettings: () async => AppSettings.openAppSettings(),
              );
            });
      }
    }
  }
}
