import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/haireditor/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/haireditor/provider/women_editor_provider.dart';

class WomenEditorScreen extends ConsumerWidget {
  static String get routeName => '/women_editor';

  const WomenEditorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorStylePickState = ref.watch(womenEditorProvider);
    const String errorStr = '서버로부터 에디터 정보를\n불러오는데 실패하였습니다.';

    return switch (editorStylePickState) {
      AsyncData(:final value) => _thumbnailListView(value, context, ref),
      AsyncError() => const ErrorScreen(errorText: errorStr),
      _ => _loadingView(context),
    };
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              context.pop();
            },
            child: const Row(
              children: [
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 24.0,
                  color: Colors.black,
                ),
                Text(
                  '사진 변경하기',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          const Text(
            'Step 2/2',
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbnailListView(
      List<EditorThumbnailModel> thumbnails,
      BuildContext context,
      WidgetRef ref,
      ) {
    final thumbnailWidth = MediaQuery.sizeOf(context).width / 2 - 40 - 5;
    return Scaffold(
      appBar: null,
      body: SafeArea(
        bottom: true,
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              _header(context),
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
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemBuilder: (BuildContext context, int index) {
                    return GestureDetector(
                      onTap: () {
                        ref.read(womenEditorProvider).whenData((editorStylePickState) {
                          ref.read(womenEditorProvider.notifier).setSelected(index);
                        });
                      },
                      child: Stack(
                        children: [
                          _thumbnailCard(thumbnails[index].thumbnailPath, thumbnailWidth / 4),
                          if (!thumbnails[index].active)
                            SizedBox.expand(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.lock, size: 48.0, color: Colors.white),
                                    SizedBox(height: 10.0),
                                    Text('추후 출시 예정', style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w400, color: Colors.white)),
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
              const SizedBox(height: 10.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumbnailCard(String imagePath, double skeletonLogoWidth) {
    return CachedNetworkImage(
      imageUrl: imagePath,
      imageBuilder: (context, imageProvider) {
        return Image(
          image: imageProvider,
          fit: BoxFit.fitWidth,
        );
      },
      placeholder: (context, url) {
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

  Widget _loadingView(BuildContext context) {
    return Scaffold(
      appBar: null,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              _header(context),
              _guideText(),
              const Expanded(child: Center(child: CircularProgressIndicator(color: PRIMARY_BLUE))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _guideText() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          '📣 원하는 스타일을 골라주세요.',
          style: TextStyle(
            color: Colors.black,
            fontSize: 17.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}