import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

class EditorResultPhotoScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor_result_photo';

  const EditorResultPhotoScreen({super.key});

  @override
  ConsumerState<EditorResultPhotoScreen> createState() => _EditorResultPhotoScreenState();
}

class _EditorResultPhotoScreenState extends ConsumerState<EditorResultPhotoScreen> with SingleTickerProviderStateMixin {
  late TabController _controller;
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
    super.dispose();
  }

  void tabListener() {
    ref.read(editorResultProvider.notifier).setSelectedIndex(_controller.index);
    GlobalKey key = ref.read(editorResultProvider).globalKeys[_controller.index];
    Scrollable.ensureVisible(key.currentContext!, alignment: 0.5, duration: const Duration(milliseconds: 350));
  }

  @override
  Widget build(BuildContext context) {
    final editorResultState = ref.watch(editorResultProvider);
    final int currentIndex = editorResultState.selectedImageIndex;

    if (editorResultState.resultImages == null) {
      return const ErrorScreen(errorText: '결과 이미지를 불러오는데 실패하였습니다.');
    }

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
                      editorResultState.resultImages![currentIndex].displayName,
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
              ),
            ),
          ),
        ],
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      backgroundColor: Colors.black,
      leading: GestureDetector(
        onTap: () {
          context.pop();
        },
        child: const Icon(
          Icons.close,
          size: 24.0,
          color: Colors.white,
        ),
      ),
      actions: [
        GestureDetector(
          onTap: () {
            savePhoto('');
          },
          child: const Icon(
            Icons.save_alt_rounded,
            size: 24.0,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _image() {
    final screenH = MediaQuery.sizeOf(context).height;
    final editorResultState = ref.watch(editorResultProvider);
    List<EditorRequestResultModel>? images = editorResultState.resultImages;
    String originalImagePath = editorResultState.originImgPath;

    return SizedBox(
      width: double.infinity,
      height: screenH / 5 * 3,
      child: TabBarView(
        controller: _controller,
        children: List.generate(
          images!.length,
          (index) {
            return Stack(
              children: [
                if (!contrastImage || !File(originalImagePath).existsSync())
                  CachedNetworkImage(
                    width: double.infinity,
                    height: screenH/5*3,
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
                          color: HbColor.midGrey,
                        ),
                        child: const Center(
                          child: Text('error'),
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
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: SvgPicture.asset(
                                  'asset/icons/contrast_icon.svg',
                                  fit: BoxFit.fitWidth,
                                ),
                              ),
                              const Text(
                                '원본대조',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
      itemCount: images == null ? 8 : images.length,
      itemBuilder: (context, index) {
        final double imgHeight = MediaQuery.sizeOf(context).height / 8.5;
        final double ratio = imgHeight / editorResultState.imgSize.height;
        final double imgWidth = editorResultState.imgSize.width * ratio;

        return GestureDetector(
          key: keys[index],
          onTap: () {
            ref.read(editorResultProvider.notifier).setSelectedIndex(index);
            _controller.animateTo(index);
            Scrollable.ensureVisible(keys[index].currentContext!, alignment: 0.5, duration: const Duration(milliseconds: 350));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: imgHeight,
                child: ClipRRect(
                  borderRadius: HbRound.borderRadiusM,
                  child: CachedNetworkImage(
                    width: imgWidth,
                    height: imgHeight,
                    imageUrl: images![index].imgUrl,
                    placeholder: (context, _) {
                      return HbSkeletonWidget(
                        animate: true,
                        width: imgWidth,
                        height: imgHeight,
                        radius: HbRound.m,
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
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(width: 10.0);
      },
    );
  }

  Future<void> savePhoto(String appDirPath) async {
    // Uint8List imageBytes = [];
    // final result = await ImageGallerySaver.saveImage(imageBytes, quality: 100);
  }
}
