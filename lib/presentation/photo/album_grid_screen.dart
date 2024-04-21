import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/photo/component/grid_photo_item.dart';
import 'package:hairbe_front/presentation/photo/hb_camera_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:image_picker/image_picker.dart';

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
        // controller: _controller,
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
          /// 급할때 이거쓰기
          // final ImagePicker picker = ImagePicker();
          // final XFile? photo = await picker.pickImage(source: ImageSource.camera);

          context.push(HbCameraScreen.routeName);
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
