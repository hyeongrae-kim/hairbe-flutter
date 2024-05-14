import 'dart:io';
import 'dart:ui';

import 'package:app_settings/app_settings.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/core/notification/notification_service.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/component/image_save_dialog.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_complete_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_loading_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_photo_screen.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_state.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:hairbe_front/user/repository/user_repository_impl.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

class EditorResultScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor_result_screen';

  const EditorResultScreen({super.key});

  @override
  ConsumerState<EditorResultScreen> createState() => _EditorResultScreenState();
}

class _EditorResultScreenState extends ConsumerState<EditorResultScreen> {
  @override
  Widget build(BuildContext context) {
    final editorResultState = ref.watch(editorResultProvider);
    return Scaffold(
      body: PopScope(
        canPop: editorResultState.fromRecord,
        child: Stack(
          children: [
            const EditorResultCompleteScreen(),
            if (!editorResultState.hasResult) _blurBackground(),
            if (!editorResultState.hasResult) const EditorResultLoadingScreen(),
            if (editorResultState.hasResult) _completeHeader(editorResultState.fromRecord),
          ],
        ),
      ),
    );
  }

  Widget _blurBackground() {
    return Positioned.fill(
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 10,
            sigmaY: 10,
          ),
          child: Container(
            color: Colors.black.withOpacity(0.5),
          ),
        ),
      ),
    );
  }

  Widget _completeHeader(bool fromRecord) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;
    return ClipRRect(
        child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 10,
              sigmaY: 10,
            ),
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                    width: double.infinity,
                    height: appbarSize,
                    margin: EdgeInsets.only(top: topPadding),
                    color: Colors.transparent,
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      GestureDetector(
                        onTap: () {
                          if (fromRecord) {
                            context.pop();
                          } else {
                            routeHome();
                          }
                        },
                        child: Icon(
                          fromRecord ? Icons.arrow_back_ios_new_rounded : Icons.home_filled,
                          size: 24.0,
                          color: Colors.black,
                        ),
                      ),
                      GestureDetector(
                          onTap: () {
                            saveAll();
                          },
                          child: const Text('전체 저장',
                              style: TextStyle(
                                fontSize: 18.0,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ))),
                    ])))));
  }

  void saveAll() async {
    final cameraAndPhotoUtils = ref.read(cameraAndPhotoUtilsProvider);
    final bool permission = await cameraAndPhotoUtils.processAlbumPermission();
    if (permission) {
      ref.read(editorResultProvider.notifier).saveAllImage();
      if (mounted) {
        showDialog(
            context: context,
            builder: (context) {
              return const ImageSaveDialog();
            });
      }
    } else {
      if (mounted) {
        showDialog(
            context: context,
            builder: (context) {
              return HbPermissionDialog(
                purpose: '헤어비 서비스를 사용하기 위해서\n앨범 권한을 전체 허용해주세요.',
                openSettings: () async => AppSettings.openAppSettings(),
              );
            });
      }
    }
  }

  void routeHome() {
    final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
    for (var i = length; i > 0; i--) {
      String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
      if (routeName != '/') {
        context.pop();
      } else {
        break;
      }
    }
  }
}