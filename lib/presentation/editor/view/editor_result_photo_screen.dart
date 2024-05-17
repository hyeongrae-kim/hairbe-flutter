import 'dart:async';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_text_only_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:intl/intl.dart';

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
                        style: const TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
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
                      height: MediaQuery.sizeOf(context).height / 8.5 + 20 + 10, // image Height + Spacer Height + Text Height
                      child: _imageList(),
                    )))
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
                if(_throttle?.isActive ?? false){
                  return;
                }
                savePhoto();
                _throttle = Timer(const Duration(milliseconds: 3000), (){
                  _throttle?.cancel();
                  _throttle==null;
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
    final screenH = MediaQuery.sizeOf(context).height;
    final editorResultState = ref.watch(editorResultProvider);
    List<EditorRequestResultModel>? images = editorResultState.resultImages;
    String originalImagePath = editorResultState.originImgPath;
    String originalImageUrl = editorResultState.originImgUrl;

    return SizedBox(
      width: double.infinity,
      height: screenH / 5 * 3,
      child: TabBarView(
        controller: _controller,
        children: List.generate(
          images.length,
          (index) {
            return Stack(
              children: [
                if (!contrastImage)
                  CachedNetworkImage(
                    width: double.infinity,
                    height: screenH / 5 * 3,
                    fit: BoxFit.cover,
                    imageUrl: images[index].imgUrl,
                    placeholder: (context, url) {
                      return HbSkeletonWidget(
                        animate: true,
                        width: double.infinity,
                        height: screenH / 5 * 3,
                        radius: HbRound.m,
                      );
                    },
                    errorWidget: (context, url, error) {
                      return Container(
                        width: double.infinity,
                        height: screenH / 5 * 3,
                        decoration: BoxDecoration(
                          borderRadius: HbRound.borderRadiusM,
                          color: Colors.black,
                        ),
                        child: const Center(
                          child: Text(
                            '이미지를 찾을 수 없습니다',
                            style: TextStyle(fontSize: 17.0, fontWeight: FontWeight.w400, color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
                if (contrastImage && !File(originalImagePath).existsSync())
                  CachedNetworkImage(
                    width: double.infinity,
                    height: screenH / 5 * 3,
                    fit: BoxFit.cover,
                    imageUrl: originalImageUrl,
                    errorWidget: (context, url, error) {
                      return Container(
                        width: double.infinity,
                        height: screenH / 5 * 3,
                        decoration: BoxDecoration(
                          borderRadius: HbRound.borderRadiusM,
                          color: Colors.black,
                        ),
                        child: const Center(
                          child: Text(
                            '원본 이미지를 찾을 수 없습니다',
                            style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w400, color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
                if (contrastImage && File(originalImagePath).existsSync())
                  Image.file(
                    File(originalImagePath),
                    height: screenH / 5 * 3,
                    width: double.infinity,
                    fit: BoxFit.cover,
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
                            child: Container(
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
                                    ])))))),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _imageList() {
    final editorResultState = ref.watch(editorResultProvider);
    List<EditorRequestResultModel>? images = editorResultState.resultImages;
    List<GlobalKey> keys = editorResultState.globalKeys;

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: images.length,
      itemBuilder: (context, index) {
        final double imgHeight = MediaQuery.sizeOf(context).height / 8.5;
        final double ratio = imgHeight / editorResultState.imgSize.height;
        final double imgWidth = editorResultState.imgSize.width * ratio;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: imgHeight,
              child: ClipRRect(
                borderRadius: HbRound.borderRadiusM,
                child: CachedNetworkImage(
                  width: imgWidth,
                  height: imgHeight,
                  imageUrl: images[index].imgUrl,
                  placeholder: (context, _) {
                    return HbSkeletonWidget(
                      animate: true,
                      width: imgWidth,
                      height: imgHeight,
                      radius: HbRound.m,
                    );
                  },
                  errorWidget: (context, url, error) {
                    return Container(
                      width: imgWidth,
                      height: imgHeight,
                      decoration: BoxDecoration(
                        borderRadius: HbRound.borderRadiusM,
                        color: Colors.white,
                      ),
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
                      child: Image(image: imageProvider, fit: BoxFit.cover),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10.0),
            SizedBox(
              height: 20.0,
              child: Text(
                images[index].displayName,
                style: const TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
                textAlign: TextAlign.left,
              ),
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
                return const HbTextOnlyDialog(title: '성공!', guide: '이미지 저장에 성공하였습니다', btnText: '확인');
              });
        } else {
          showDialog(
              context: context,
              builder: (context) {
                return const HbTextOnlyDialog(title: '실패', guide: '이미지 저장에 실패하였습니다', btnText: '확인');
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
