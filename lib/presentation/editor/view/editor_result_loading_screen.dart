import 'dart:io';
import 'dart:ui';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/core/notification/notification_service.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_one_btn_dialog.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:permission_handler/permission_handler.dart';

class EditorResultLoadingScreen extends ConsumerWidget {
  const EditorResultLoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorResultState = ref.watch(editorResultProvider);
    final int waitRank = editorResultState.waitRank;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0, left: 20.0, right: 20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _header(context),
          Expanded(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(50.0),
                  child: ClipRRect(
                    borderRadius: HbRound.borderRadiusXl,
                    child: Image.file(
                      File(editorResultState.originImgPath),
                    ),
                  ),
                ),
                ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 6,
                      sigmaY: 6,
                    ),
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                )
              ],
            ),
          ),
          const Text(
            '헤어 스타일을 생성하고 있어요...',
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 10.0),
              const Text(
                '화면에서 벗어나도\n이미지 생성은 중단되지 않아요!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10.0),
              Text(
                '대기 순위: ${waitRank + 1}',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: HbColor.darkGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 50.0),
          Column(
            children: [
              HbResponsiveButton(
                onTap: () async {
                  NotificationService notificationService = ref.read(notificationProvider);
                  final status = await notificationService.getNotificationPermission();
                  if (!status) {
                    if (context.mounted) {
                      showDialog(
                          context: context,
                          builder: (context) {
                            return HbPermissionDialog(
                              purpose: '생성완료 알림 수신을 위해\n설정에서 알림을 허용해주세요.',
                              openSettings: () async => AppSettings.openNotificationSettings(),
                            );
                          });
                    }
                  } else {
                    if(context.mounted){
                      showDialog(context: context, builder: (context){
                        return HbOneBtnDialog(guide: '알림 설정을 완료하였습니다.', btnText: '확인', onBtnTap: () => context.pop());
                      });
                    }
                  }
                },
                buttonText: '🔔 생성 완료시 알림받기',
                buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
                btnSize: HbSize.btnS.size,
                color: HbColor.primaryColor,
                borderRadius: HbRound.borderRadiusM,
              ),
              const SizedBox(height: 10.0),
              HbResponsiveButton(
                onTap: () {
                  final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
                  for (var i = length; i > 0; i--) {
                    String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
                    if (routeName != '/') {
                      context.pop();
                    } else {
                      break;
                    }
                  }
                },
                buttonText: '닫기',
                buttonTextStyle: HbTypos.btnTextStyleS,
                btnSize: HbSize.btnS.size,
                color: HbColor.darkGrey,
                borderRadius: HbRound.borderRadiusM,
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;
    return Container(
      width: double.infinity,
      height: appbarSize,
      margin: EdgeInsets.only(top: topPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () {
              final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
              for (var i = length; i > 0; i--) {
                String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
                if (routeName != '/') {
                  context.pop();
                } else {
                  break;
                }
              }
            },
            icon: Icon(
              Icons.close,
              size: HbSize.appBarIcon.size,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}