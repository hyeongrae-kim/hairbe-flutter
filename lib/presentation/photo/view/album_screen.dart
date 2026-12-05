import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/exception/base_exception.dart';
import 'package:hairbe_front/presentation/util/camera_and_photo_utils.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_style_pick_provider.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_state_provider.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_style_pick_screen.dart';
import 'package:hairbe_front/presentation/photo/provider/album_state.dart';
import 'package:hairbe_front/presentation/photo/provider/album_provider.dart';
import 'package:hairbe_front/presentation/photo/view/album_grid_screen.dart';
import 'package:hairbe_front/presentation/photo/view/hb_camera_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

class AlbumScreen extends ConsumerWidget {
  static String get routeName => '/album_screen';

  const AlbumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumState = ref.watch(albumProvider);
    final bool freeGeneration = ref.read(editorStateProvider).freeGeneration;
    const String errorStr = '앨범을 불러오는데 실패하였습니다.';

    return switch (albumState) {
      AsyncData(:final value) => _albumTabBarView(value, context, ref, freeGeneration),
      AsyncError() => const ErrorScreen(errorText: errorStr),
      _ => _loadingView(context, freeGeneration),
    };
  }

  AppBar _appBar(BuildContext context, bool freeGeneration) {
    return AppBar(
      backgroundColor: null,
      centerTitle: false,
      title: freeGeneration
          ? null
          : const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Step 1/2',
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                textAlign: TextAlign.right,
              ),
            ),
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: HbSize.appBarIcon.size,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _loadingView(BuildContext context, bool freeGeneration) {
    return Scaffold(
      appBar: _appBar(context, freeGeneration),
      body: Center(
        child: CircularProgressIndicator(
          color: HbColor.primaryColor,
        ),
      ),
    );
  }

  Widget _albumTabBarView(AlbumState albumState, BuildContext context, WidgetRef ref, bool freeGeneration) {
    if (albumState.albums.isEmpty) {
      return _emptyView(context, ref, freeGeneration);
    }

    return DefaultTabController(
      initialIndex: 0,
      length: albumState.albums.length,
      child: Scaffold(
        appBar: _appBar(context, freeGeneration),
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
                children: albumState.images.asMap().entries.map((entry) => AlbumGridScreen(albumIndex: entry.key)).toList(),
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
          Flexible(
            child: Text(
              '📣 헤어 생성에 사용할 사진 한장을 골라주세요.',
              style: TextStyle(
                color: Colors.black,
                fontSize: 15.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyView(BuildContext context, WidgetRef ref, bool freeGeneration) {
    return Scaffold(
      appBar: _appBar(context, freeGeneration),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '앨범에 사진이 존재하지 않아요.\n촬영을 통해서도 서비스를 계속 이용할 수 있어요!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 30.0),
              HbResponsiveButton(
                onTap: () async {
                  final cameraAndPhotoUtils = ref.read(cameraAndPhotoUtilsProvider);
                  bool granted = await cameraAndPhotoUtils.processCameraPermission();
                  if(!granted){
                    if(context.mounted){
                      showDialog(
                          context: context,
                          builder: (context) {
                            return HbPermissionDialog(
                              purpose: '카메라 접근을 위해\n접근 권한을 허용해주세요',
                              openSettings: () async => AppSettings.openAppSettings(),
                            );
                          });
                    }
                  } else{
                    if(!context.mounted) return;
                    String? path = await context.push(HbCameraScreen.routeName);
                    if(path==null) return;

                    final bool free = ref.read(editorStateProvider).freeGeneration;
                    if (free) {
                      try{
                        await ref.read(editorStateProvider.notifier).requestGenerateFreeImage();
                        if (context.mounted) context.push(EditorResultScreen.routeName);
                      } on BaseException catch(e){
                        if(context.mounted){
                          showDialog(context: context, builder: (context){
                            return HbErrorDialog(errorType: e.type, errorText: e.message);
                          });
                        }
                      }
                    } else {
                      if (ref.read(editorStylePickProvider).hasValue) await ref.read(editorStylePickProvider.notifier).fetchData();
                      if (context.mounted) context.push(EditorStylePickScreen.routeName);
                    }
                  }
                },
                buttonText: '사진 촬영하러 가기',
                buttonTextStyle: const TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
                btnSize: HbSize.btnL.size,
                color: HbColor.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
