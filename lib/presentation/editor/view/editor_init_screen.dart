import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/util/camera_and_photo_utils.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_state.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_state_provider.dart';
import 'package:hairbe_front/presentation/editor/provider/gender.dart';
import 'package:hairbe_front/presentation/photo/view/album_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_permission_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';

class EditorInitScreen extends ConsumerWidget {
  static String get routeName => '/editor_init';

  const EditorInitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safePadding = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      body: Stack(children: [
        _backgroundImg(),
        _header(context),
        Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.only(left: 20.0, right: 20.0, bottom: safePadding + 10),
              child: Column(children: [
                _editorPayServiceButton(context, ref),
                const SizedBox(height: 10.0),
                _editorFreeServiceButton(context, ref),
              ]),
            )),
      ]),
    );
  }

  Widget _backgroundImg() {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Image.asset(
        'asset/img/editor_init_image.png',
        fit: BoxFit.fitWidth,
      ),
    );
  }

  Widget _header(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final appbarSize = AppBar().preferredSize.height;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
          width: double.infinity,
          height: appbarSize,
          margin: EdgeInsets.only(top: topPadding),
          color: null,
          child: Row(children: [
            GestureDetector(
                onTap: () {
                  context.pop();
                },
                child: Icon(
                  Icons.close,
                  size: HbSize.appBarIcon.size,
                  color: Colors.white,
                )),
          ])),
    );
  }

  Widget _editorPayServiceButton(BuildContext context, WidgetRef ref) {
    return HbResponsiveButton(
      onTap: () {
        ref.read(editorStateProvider.notifier).setFreeGeneration(false);
        _showSelectGenderBottomSheet(context);
      },
      buttonText: '다양한 헤어스타일 체험하기',
      buttonTextStyle: HbTypos.btnTextStyleL.copyWith(color: Colors.white),
      btnSize: HbSize.btnL.size,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: HbColor.primaryGradientColor,
      ),
    );
  }

  Widget _editorFreeServiceButton(BuildContext context, WidgetRef ref) {
    return HbResponsiveButton(
      onTap: () {
        ref.read(editorStateProvider.notifier).setFreeGeneration(true);
        _showSelectGenderBottomSheet(context);
      },
      buttonText: '오늘의 무료 스타일 체험해보기',
      buttonTextStyle: HbTypos.btnTextStyleL.copyWith(color: Colors.black),
      btnSize: HbSize.btnL.size,
      color: HbColor.lightGrey,
    );
  }

  void _showSelectGenderBottomSheet(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (context) {
          return Consumer(builder: (context, ref, _) {
            EditorState editorState = ref.watch(editorStateProvider);
            bool freeGeneration = editorState.freeGeneration;

            const String title = '성별을 선택해주세요.';
            const String buttonText = '사진 선택하러 가기';
            final String subTitle = freeGeneration ? '선택된 성별로, 두장의 헤어스타일이 생성됩니다.' : '선택된 성별로, 10장의 헤어스타일이 생성됩니다.';

            return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(topLeft: HbRound.radiusXl, topRight: HbRound.radiusXl),
                  color: Colors.white,
                ),
                width: double.infinity,
                child: SafeArea(
                    bottom: true,
                    child: IntrinsicHeight(
                        child: Padding(
                            padding: const EdgeInsets.only(top: 20.0, bottom: 20.0, left: 20.0, right: 20.0),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const SizedBox(height: 5.0),
                              Text(
                                title,
                                style: HbTypos.btmSheetTitleTextStyle,
                              ),
                              const SizedBox(height: 5.0),
                              Text(
                                subTitle,
                                style: HbTypos.btmSheetSubTitleTextStyle,
                              ),
                              const SizedBox(height: 20.0),
                              Transform.translate(
                                offset: const Offset(-8, 0),
                                child: RadioListTile(
                                  title: Text(Gender.women.genderKo),
                                  value: Gender.women,
                                  groupValue: editorState.gender,
                                  activeColor: HbColor.primaryColor,
                                  onChanged: (value) {
                                    if (value != null) {
                                      ref.read(editorStateProvider.notifier).setGender(value);
                                    }
                                  },
                                  visualDensity: const VisualDensity(
                                    horizontal: VisualDensity.minimumDensity,
                                    vertical: VisualDensity.minimumDensity,
                                  ),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              const SizedBox(height: 5.0),
                              Transform.translate(
                                offset: const Offset(-8, 0),
                                child: RadioListTile(
                                  title: Text('${Gender.man.genderKo} (추후 업데이트 예정)'),
                                  value: Gender.man,
                                  groupValue: editorState.gender,
                                  activeColor: HbColor.primaryColor,
                                  onChanged: null,
                                  visualDensity: const VisualDensity(
                                    horizontal: VisualDensity.minimumDensity,
                                    vertical: VisualDensity.minimumDensity,
                                  ),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              const SizedBox(height: 20.0),
                              Expanded(
                                child: HbResponsiveButton(
                                  onTap: () async {
                                    final cameraAndPhotoUtils = ref.read(cameraAndPhotoUtilsProvider);
                                    final bool permission = await cameraAndPhotoUtils.processAlbumPermission();
                                    if (permission) {
                                      if (context.mounted) {
                                        context.pop();
                                        context.push(AlbumScreen.routeName);
                                      }
                                    } else {
                                      if (context.mounted) {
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
                                  },
                                  buttonText: buttonText,
                                  buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
                                  btnSize: HbSize.btnS.size,
                                  color: HbColor.primaryColor,
                                  borderRadius: HbRound.borderRadiusM,
                                ),
                              )
                            ])))));
          });
        });
  }
}
