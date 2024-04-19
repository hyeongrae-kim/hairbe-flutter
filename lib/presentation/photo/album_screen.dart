import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/presentation/photo/album_state.dart';
import 'package:hairbe_front/presentation/photo/album_view_model.dart';
import 'package:hairbe_front/presentation/photo/photo_grid_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

class AlbumScreen extends ConsumerWidget {
  static String get routeName => '/album_screen';

  const AlbumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumState = ref.watch(albumViewModelProvider);
    const String errorStr = '앨범을 불러오는데 실패하였습니다.';

    return switch (albumState) {
      AsyncData(:final value) => _albumTabBarView(value, context),
      AsyncError() => const ErrorScreen(errorText: errorStr),
      _ => _loadingView(context),
    };
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      backgroundColor: null,
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 24.0,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _loadingView(BuildContext context) {
    return Scaffold(
      appBar: _appBar(context),
      body: Center(
        child: CircularProgressIndicator(
          color: HbColor.primaryColor,
        ),
      ),
    );
  }

  Widget _albumTabBarView(AlbumState albumState, BuildContext context) {
    if (albumState.albums.isEmpty) {
      return _emptyView();
    }

    return DefaultTabController(
      initialIndex: 0,
      length: albumState.albums.length,
      child: Scaffold(
        appBar: _appBar(context),
        body: Column(
          children: [
            _guideText(),
            TabBar(
              tabs: albumState.albums.map((e) => Tab(text: e.name)).toList(),
              isScrollable: true,
              indicatorColor: Colors.black,
              labelColor: Colors.black,
              labelStyle: const TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w500,
              ),
              unselectedLabelColor: Colors.black,
              unselectedLabelStyle: const TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w300,
              ),
              tabAlignment: TabAlignment.start,
            ),
            Expanded(
              child: TabBarView(
                children: albumState.images.asMap().entries.map((entry) => PhotoGridScreen(albumIndex: entry.key)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guideText() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            '📣 헤어 생성에 사용할 사진 한장을 골라주세요.',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyView() {
    return Scaffold(
      body: Center(
        child: HbResponsiveButton(
          onTap: () {},
          buttonText: '사진 촬영하러 가기',
          buttonTextStyle: const TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          btnSize: HbSize.btnL.size,
        ),
      ),
    );
  }
}
