import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/common/view/album_screen.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:intl/intl.dart';

import '../../common/const/colors.dart';
import '../../common/const/default_values.dart';
import '../provider/hair_editor_state_provider.dart';

void showImageGeneratingDialog(BuildContext context) {
  final double screenW = MediaQuery.sizeOf(context).width;
  final double dialogW = screenW > DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW;

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Consumer(builder: (context, ref, _) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: IntrinsicHeight(
            child: SizedBox(
              width: dialogW,
              child: Padding(
                padding: const EdgeInsets.only(top: 20.0, bottom: 10.0, left: 16.0, right: 16.0),
                child: Column(
                  children: [
                    SizedBox(
                      width: dialogW / 3,
                      height: dialogW / 3,
                      child: Image.asset(
                        'asset/img/error_dialog_img.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    Text(
                      Intl.message('hasProcessingImgMsg'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    GestureDetector(
                      onTap: () {
                        context.pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        decoration: BoxDecoration(
                          color: PRIMARY_BLUE,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Center(
                          child: Text(
                            Intl.message('confirmButton'),
                            style: const TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // const SizedBox(height: 10.0),
                    TextButton(
                      onPressed: () async {
                        /// 기존 데이터 삭제
                        ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
                        await ref.read(hairEditorRepositoryImplProvider).removeEditorImageLocalValues();

                        /// album page 이동
                        final bool granted = await ref.read(cameraAndPhotoUtilsProvider).processAlbumPermission();
                        if(granted){
                          if(context.mounted) {
                            context.pop();
                            context.push(AlbumScreen.routeName);
                          }
                        } else {
                          if(context.mounted) {
                            context.pop();
                            showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
                          }
                        }
                      },
                      child: Text(
                        Intl.message('ignorePastImgButton'),
                        style: const TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      });
    },
  );
}
