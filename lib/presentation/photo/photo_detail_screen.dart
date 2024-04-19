import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/photo/photo_detail_screen_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

class PhotoDetailScreen extends ConsumerWidget {
  static String get routeName => '/photo_detail_screen';

  const PhotoDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AssetEntity? assetEntity = ref.watch(photoDetailScreenProvider);
    return Scaffold(
      appBar: _appBar(context),
      body: Center(
        child: assetEntity == null
            ? CircularProgressIndicator(color: HbColor.primaryColor)
            : SizedBox(
                width: double.infinity,
                child: AssetEntityImage(
                  assetEntity,
                  isOriginal: true,
                  fit: BoxFit.fitWidth,
                ),
              ),
      ),
    );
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
}
