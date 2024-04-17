import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/presentation/photo/album_state.dart';
import 'package:hairbe_front/presentation/photo/album_view_model.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

class AlbumScreen extends ConsumerStatefulWidget {
  static String get routeName => '/album_screen';

  const AlbumScreen({super.key});

  @override
  ConsumerState<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends ConsumerState<AlbumScreen> {
  @override
  Widget build(BuildContext context) {
    final albumState = ref.watch(albumViewModelProvider);
    const String errorStr = '앨범을 불러오는데 실패하였습니다.';

    return switch (albumState) {
      AsyncData(:final value) => _albumTabBarView(value),
      AsyncError() => const ErrorScreen(errorText: errorStr),
      _ => _loadingView(),
    };
  }

  AppBar _appBar() {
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

  Widget _loadingView() {
    return Scaffold(
      appBar: _appBar(),
      body: Center(
        child: CircularProgressIndicator(
          color: HbColor.primaryColor,
        ),
      ),
    );
  }

  Widget _albumTabBarView(AlbumState albumState) {
    final double screenW = MediaQuery.sizeOf(context).width;

    if(albumState.albums.isEmpty){
      return _emptyView();
    }
    return DefaultTabController(
      initialIndex: 0,
      length: albumState.albums.length,
      child: Scaffold(
        appBar: _appBar(),
        body: Column(
          children: [
            _guideText(),
            TabBar(
              tabs: albumState.albums.map((e) => Tab(text: e.name)).toList(),
              onTap: (int idx){

              },
              isScrollable: true,
              indicatorColor: Colors.black,
              labelColor: Colors.black,
              labelStyle: const TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w500,
              ),
              unselectedLabelColor: Colors.black,
              unselectedLabelStyle: const TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w300,
              ),
              tabAlignment: TabAlignment.start,
            ),
            Expanded(
              child: TabBarView(
                children: albumState.images.map((e) => _gridAlbumView(e, screenW)).toList(),
              ),
            ),
          ],
        ),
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
              fontSize: 15.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gridAlbumView(List<AssetEntity> albumImages, double screenW){
    return GridView(
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
      children: albumImages.map((AssetEntity e) {
        if(e.id == 'camera'){
          return _cameraItem();
        } else {
          return _gridPhotoItem(e, 1, (screenW-4)/3);
        }
      }).toList(),
    );
  }

  Widget _gridPhotoItem(AssetEntity assetEntity, int idx, double gridWidth){
    return Padding(
      padding: idx % 3 == 0
          ? const EdgeInsets.only(
        left: 1.0,
        bottom: 2.0,
      )
          : (idx - 1) % 3 == 0
          ? const EdgeInsets.only(
        right: 1.0,
        bottom: 2.0,
      )
          : const EdgeInsets.only(
        right: 1.0,
        left: 1.0,
        bottom: 2.0,
      ),
      child: Stack(
        children: [
          AssetEntityImage(
            assetEntity,
            isOriginal: false,
            width: gridWidth,
            height: gridWidth,
            fit: BoxFit.cover,
          ),
        ],
      ),
    );
  }

  Widget _cameraItem(){
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 2.0,
        right: 1.0,
      ),
      child: Container(
        color: Colors.grey.withOpacity(0.5),
        child: const Icon(
          Icons.camera_alt_rounded,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }
}
