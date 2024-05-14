import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/exception/base_exception.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/presentation/editor/controller/editor_style_pick_provider.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_screen.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state_provider.dart';
import 'package:hairbe_front/presentation/editor/view/editor_style_pick_screen.dart';
import 'package:hairbe_front/presentation/photo/component/grid_photo_item.dart';
import 'package:hairbe_front/presentation/photo/hb_camera_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';

import 'album_view_model.dart';

class AlbumGridScreen extends ConsumerStatefulWidget {
  final int albumIndex;

  const AlbumGridScreen({
    required this.albumIndex,
    super.key,
  });

  @override
  ConsumerState<AlbumGridScreen> createState() => _PhotoGridScreenState();
}

class _PhotoGridScreenState extends ConsumerState<AlbumGridScreen> {
  Timer? _throttle;

  void _loadData() => ref.read(albumViewModelProvider.notifier).getPhotos(widget.albumIndex);

  @override
  void initState() {
    super.initState();
    ref.read(albumViewModelProvider.notifier).setCurrentPageInit();
  }

  @override
  void dispose() {
    _throttle?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.sizeOf(context).width;
    final state = ref.watch(albumViewModelProvider);

    if (state.value == null) {
      return Center(child: CircularProgressIndicator(color: HbColor.primaryColor));
    }

    final albumImages = state.requireValue.images[widget.albumIndex];

    return NotificationListener(
      onNotification: (ScrollNotification scroll) {
        final scrollPosition = scroll.metrics.pixels / scroll.metrics.maxScrollExtent;
        if (scrollPosition > 0.6) {
          if(_throttle?.isActive ?? false){
            return false;
          }
          _throttle = Timer(const Duration(milliseconds: 500), _loadData);
        }
        return false;
      },
      child: GridView(
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
        children: albumImages.asMap().entries.map((entry) {
          if (entry.value.id == 'camera') {
            return _cameraItem();
          } else {
            return GridPhotoItem(
              assetEntity: entry.value,
              idx: entry.key,
              gridWidth: (screenW - 4) / 3,
            );
          }
        }).toList(),
      ),
    );
  }

  Widget _cameraItem() {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 2.0,
        right: 1.0,
      ),
      child: GestureDetector(
        onTap: () async {
          final cameraAndPhotoUtils = ref.read(cameraAndPhotoUtilsProvider);
          bool granted = await cameraAndPhotoUtils.processCameraPermission();
          if(!granted){
            if(mounted){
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
            if(!mounted) return;
            String? path = await context.push(HbCameraScreen.routeName);
            if(path==null) return;

            final bool free = ref.read(editorStateProvider).freeGeneration;
            if (free) {
              try{
                await ref.read(editorStateProvider.notifier).requestGenerateFreeImage();
                if (mounted) context.push(EditorResultScreen.routeName);
              } on BaseException catch(e){
                if(mounted){
                  showDialog(context: context, builder: (context){
                    return HbErrorDialog(errorType: e.type, errorText: e.message);
                  });
                }
              }
            } else {
              if (ref.read(editorStylePickProvider).hasValue) await ref.read(editorStylePickProvider.notifier).fetchData();
              if (mounted) context.push(EditorStylePickScreen.routeName);
            }
          }
        },
        child: Container(
          color: Colors.grey.withOpacity(0.5),
          child: const Icon(
            Icons.camera_alt_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
      ),
    );
  }
}
