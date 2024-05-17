import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/presentation/photo/photo_detail_screen_provider.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

class PhotoDetailScreen extends ConsumerWidget {
  static String get routeName => '/photo_detail_screen';

  const PhotoDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AssetEntity? assetEntity = ref.watch(photoDetailScreenProvider);
    if (assetEntity == null) {
      return const ErrorScreen(errorText: '이미지에 문제가 발생하였습니다.');
    }

    int screenW = MediaQuery.sizeOf(context).width.toInt();
    int screenH = MediaQuery.sizeOf(context).height.toInt();
    bool equalRatio = assetEntity.width / assetEntity.height == screenW / screenH;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Padding(
            padding: equalRatio ? const EdgeInsets.symmetric(horizontal: 40.0) : EdgeInsets.zero,
            child: Center(
              child: SizedBox(
                width: double.infinity,
                child: AssetEntityImage(
                  assetEntity,
                ),
              ),
            ),
          ),
          Positioned(top: 0, child: _header(context)),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        height: appbarSize,
        margin: EdgeInsets.only(top: topPadding),
        color: null,
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                context.pop();
              },
              child: Icon(
                Icons.close,
                size: HbSize.appBarIcon.size,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
