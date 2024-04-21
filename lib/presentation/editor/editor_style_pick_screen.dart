import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/domain/model/editor_thumbnail_model.dart';
import 'package:hairbe_front/presentation/editor/editor_payment_screen.dart';
import 'package:hairbe_front/presentation/editor/editor_style_pick_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';

import '../../common/view/error_screen.dart';

class EditorStylePickScreen extends ConsumerWidget {
  static String get routeName => '/editor_style_pick';

  const EditorStylePickScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorStylePickState = ref.watch(editorStylePickProvider);
    const String errorStr = '서버로부터 에디터 정보를\n불러오는데 실패하였습니다.';

    return switch (editorStylePickState) {
      AsyncData(:final value) => _thumbnailListView(value.thumbnailImages, context, ref),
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
                  // itemCount: thumbnails.length,
                  itemCount: 8,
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
                        ref.read(editorStylePickProvider).whenData((editorStylePickState) {
                          final bool max = editorStylePickState.maxSelect;
                          final List<bool> selected = editorStylePickState.selected;
                          if(max && !selected[index]){
                            /// Todo: show MaxDialog
                          } else {
                            ref.read(editorStylePickProvider.notifier).setSelected(index);
                          }
                        });
                      },
                      child: Stack(
                        children: [
                          Container(
                            width: (MediaQuery.sizeOf(context).width - 40 - 5) / 2,
                            height: ((MediaQuery.sizeOf(context).width - 40 - 5) / 2) * 4 / 3,
                            decoration: BoxDecoration(
                              color: HbColor.midGrey,
                            ),
                          ),
                          //   Container(
                          //     width: double.infinity,
                          //     child: Image.network(
                          //       thumbnails[index].thumbnailUrl,
                          //       errorBuilder: (_, error, stackTrace){
                          //         return Container(
                          //           color: Colors.yellow,
                          //           width: 300,
                          //           height: 400,
                          //         );
                          //       },
                          //     ),
                          //   ),
                          Container(
                            width: (MediaQuery.sizeOf(context).width - 40 - 5) / 2,
                            height: ((MediaQuery.sizeOf(context).width - 40 - 5) / 2) * 4 / 3,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              border: ref.read(editorStylePickProvider).requireValue.selected[index] ? Border.all(color: HbColor.primaryColor, width: 3.0) : null,
                            ),
                          ),
                          if(ref.read(editorStylePickProvider).requireValue.selected[index])
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                margin: const EdgeInsets.all(10.0),
                                width: 30.0,
                                height: 30.0,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: HbColor.primaryColor,
                                ),
                                child: const Icon(Icons.check, color: Colors.white, size: 20.0),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10.0),
              _goPaymentPageButton(context, ref),
            ],
          ),
        ),
      ),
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
              Expanded(child: Center(child: CircularProgressIndicator(color: HbColor.primaryColor))),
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
          '📣 원하는 스타일을 5장 골라주세요.',
          style: TextStyle(
            color: Colors.black,
            fontSize: 17.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _loadingThumbnail() {
    return Container();
  }

  Widget _thumbnailCard() {
    return Container();
  }

  Widget _goPaymentPageButton(BuildContext context, WidgetRef ref) {
    final editorStylePickState = ref.watch(editorStylePickProvider);
    bool maxSelect = editorStylePickState is AsyncData ? editorStylePickState.requireValue.maxSelect : false;
    return HbResponsiveButton(
      onTap: () {
        if(maxSelect){
          ref.read(editorStylePickProvider.notifier).setSelectedStyle();
          context.push(EditorPaymentScreen.routeName);
        }
      },
      buttonText: '다음',
      buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
      btnSize: HbSize.btnS.size,
      borderRadius: HbRound.borderRadiusM,
      color: maxSelect ? HbColor.primaryColor : HbColor.midGrey,
    );
  }

  Widget _tabBar() {
    const List<String> tabTextList = ['카테고리', '전체'];

    return TabBar(
      tabs: tabTextList.map((text) => Tab(text: text)).toList(),
      isScrollable: false,
      indicatorColor: Colors.black,
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: Colors.black,
      labelStyle: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelColor: Colors.black,
      unselectedLabelStyle: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w300,
      ),
      dividerColor: HbColor.midGrey,
    );
  }
}
