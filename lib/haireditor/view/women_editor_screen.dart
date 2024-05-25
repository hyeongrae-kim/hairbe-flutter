import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/haireditor/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_process_text_provider.dart';
import 'package:hairbe_front/haireditor/provider/women_editor_provider.dart';
import 'package:hairbe_front/haireditor/view/editor_result_screen.dart';
import 'package:intl/intl.dart';

class WomenEditorScreen extends ConsumerStatefulWidget {
  static String get routeName => '/women_editor';

  const WomenEditorScreen({super.key});

  @override
  ConsumerState<WomenEditorScreen> createState() => _WomenEditorScreenState();
}

class _WomenEditorScreenState extends ConsumerState<WomenEditorScreen> {
  bool loading = false;

  @override
  void initState() {
    GACustomEvents.logScreenView('[V2] WomanEditorScreen');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final editorStylePickState = ref.watch(womenEditorProvider);
    final String errorStr = Intl.message('errorMsgEditorServer');

    return switch (editorStylePickState) {
      AsyncData(:final value) => _thumbnailListView(value),
      AsyncError() => ErrorScreen(errorText: errorStr),
      _ => _loadingView(),
    };
  }

  Widget _header() {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;
    return Container(
      width: double.infinity,
      height: appbarSize,
      margin: EdgeInsets.only(top: topPadding),
      color: null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              context.pop();
            },
            child: Row(
              children: [
                const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 24.0,
                  color: Colors.black,
                ),
                Text(
                  Intl.message('changePhotoButton'),
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbnailListView(List<EditorThumbnailModel> thumbnails) {
    final thumbnailWidth = MediaQuery.sizeOf(context).width / 2 - 40 - 5;
    return Scaffold(
      appBar: null,
      body: Stack(
        children: [
          SafeArea(
            top: false,
            bottom: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  _header(),
                  _guideText(),
                  const SizedBox(height: 10.0),
                  Expanded(
                    child: GridView.builder(
                      itemCount: thumbnails.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 5,
                        crossAxisSpacing: 5,
                        childAspectRatio: 3 / 4,
                      ),
                      // physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () async {
                            if(loading || !thumbnails[index].active) {
                              return;
                            }
                            setState(() {
                              loading = true;
                            });
                            GACustomEvents.logButtonClick('[V2] WomanThumbnailButton_${thumbnails[index].thumbnailDisplayName}');
                            final result = await ref.read(womenEditorProvider.notifier).generateImage(index);
                            if(result==-1){
                              setState(() {
                                loading = false;
                              });
                              if(context.mounted) showErrorDialog(context, Intl.message('errorMsgImageProcess'));
                            } else {
                              if (context.mounted) {
                                ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.loading);
                                ref.read(imageProcessTextProvider.notifier).update((state) => IMAGE_PROCESS_FIRST_TEXT);
                                setState(() {
                                  loading = false;
                                });
                                context.push(EditorResultScreen.routeName);
                              }
                            }
                          },
                          child: Stack(
                            children: [
                              _thumbnailCard(thumbnails[index].thumbnailPath, thumbnailWidth / 4),
                              if (!thumbnails[index].active)
                                SizedBox.expand(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.lock, size: 48.0, color: Colors.white),
                                        const SizedBox(height: 10.0),
                                        Text(Intl.message('editorSelectorCloseButton'), style: const TextStyle(fontSize: 13.0, fontWeight: FontWeight.w400, color: Colors.white)),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // const SizedBox(height: 10.0),
                ],
              ),
            ),
          ),
          if(loading) Positioned.fill(child: Container(color: Colors.black.withOpacity(0.5), child:  const Center(child: CircularProgressIndicator(color: Colors.white))))
        ],
      ),
    );
  }

  Widget _thumbnailCard(String imagePath, double skeletonLogoWidth) {
    return CachedNetworkImage(
      imageUrl: imagePath,
      imageBuilder: (context, imageProvider) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: Image(
            image: imageProvider,
            fit: BoxFit.fitWidth,
          ),
        );
      },
      placeholder: (context, url) {
        return SizedBox.expand(
            child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  color: LIGHT_GREY,
                ),
                child: Center(
                    child: Image.asset(
                      'asset/img/skeleton_logo.webp',
                      width: skeletonLogoWidth,
                      fit: BoxFit.fitWidth,
                    ))));
      },
      errorWidget: (context, url, error) {
        return SizedBox.expand(
            child: Container(
                color: LIGHT_GREY,
                child: Center(
                    child: Image.asset(
                      'asset/img/skeleton_logo.webp',
                      width: skeletonLogoWidth,
                      fit: BoxFit.fitWidth,
                    ))));
      },
    );
  }

  Widget _loadingView() {
    return Scaffold(
      appBar: null,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              _header(),
              _guideText(),
              const Expanded(child: Center(child: CircularProgressIndicator(color: PRIMARY_BLUE))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _guideText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          Intl.message('getStyleGuide'),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 17.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}