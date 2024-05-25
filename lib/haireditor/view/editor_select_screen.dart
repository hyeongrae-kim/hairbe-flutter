import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/default_appbar.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/album_screen.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:hairbe_front/haireditor/view/editor_result_screen.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

import '../../common/const/colors.dart';
import '../component/editor_dialog.dart';
import '../component/image_generating_dialog.dart';

class EditorSelectScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor';

  const EditorSelectScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EditorSelectScreen> createState() => _EditorSelectScreenState();
}

class _EditorSelectScreenState extends ConsumerState<EditorSelectScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    GACustomEvents.logScreenView('HairEditorSelectScreen');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      try{
        await ref.read(hairEditorProvider.notifier).checkEditorState();
      } catch(e) {
        if(mounted) showErrorDialog(context, '에디터 서버에\n문제가 발생하였습니다.');
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenH = MediaQuery.sizeOf(context).height;
    final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);

    return DefaultLayout(
      appbar: defaultAppBar(
        context: context,
        title: Intl.message('aiHairEditor'),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: ListView(
          children: [
            if (hairEditorState == HairEditorState.complete)
              Column(
                children: [
                  const SizedBox(height: 10.0),
                  GestureDetector(
                    onTap: () {
                      GACustomEvents.logButtonClick('CheckResultImageButton');
                      context.push(EditorResultScreen.routeName);
                    },
                    child: const _CompletePhotoButton(),
                  ),
                ],
              ),
            const SizedBox(height: 10.0),
            GestureDetector(
              onTap: () async {
                GACustomEvents.logButtonClick('[V2] WomenEditorButton');
                ref.read(hairEditorPartTypeProvider.notifier).update((state) => WOMAN_EDITOR);
                if (hairEditorState == HairEditorState.loading) {
                  showImageGeneratingDialog(context);
                  return;
                } else {
                  final bool granted = await ref.read(cameraAndPhotoUtilsProvider).processAlbumPermission();
                  if(granted){
                    if(context.mounted) context.push(AlbumScreen.routeName);
                  } else {
                    if(context.mounted) showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
                  }
                }
              },
              child: EditorAnimationCard(
                beforeImgUrl: 'asset/img/home_editor2-1.png',
                afterImgUrl: 'asset/img/home_editor2-2.png',
                title: Intl.message('lengthCreateButtonTitle'),
                description: Intl.message('lengthCreateButtonDesc'),
              ),
            ),
            const SizedBox(height: 24.0),
            GestureDetector(
              onTap: () async {
                GACustomEvents.logButtonClick('BangEditorButton');
                ref.read(hairEditorPartTypeProvider.notifier).update((state) => BANG_EDITOR);
                if (hairEditorState == HairEditorState.loading) {
                  showImageGeneratingDialog(context);
                  return;
                } else {
                  final bool granted = await ref.read(cameraAndPhotoUtilsProvider).processAlbumPermission();
                  if(granted){
                    if(context.mounted) context.push(AlbumScreen.routeName);
                  } else {
                    if(context.mounted) showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
                  }
                }
              },
              child: EditorAnimationCard(
                beforeImgUrl: 'asset/img/home_editor1-1.png',
                afterImgUrl: 'asset/img/home_editor1-2.png',
                title: Intl.message('bangCreateButtonTitle'),
                description: Intl.message('bangCreateButtonDesc'),
              ),
            ),
            const SizedBox(height: 24.0),
            GestureDetector(
              onTap: () async {
                GACustomEvents.logButtonClick('MenEditorButton');
                ref.read(hairEditorPartTypeProvider.notifier).update((state) => MEN_EDITOR);
                ref.read(hairEditorGenderProvider.notifier).update((state) => Gender.man);
                if (hairEditorState == HairEditorState.loading) {
                  showImageGeneratingDialog(context);
                  return;
                } else {
                  final bool granted = await ref.read(cameraAndPhotoUtilsProvider).processAlbumPermission();
                  if(granted){
                    if(context.mounted) onMenEditorClick(screenH, context);
                  } else {
                    if(context.mounted) showPermissionDialog(context, Intl.message('albumAccessRightsDesc'));
                  }
                }
              },
              child: EditorAnimationCard(
                beforeImgUrl: 'asset/img/man_editor4-1.png',
                afterImgUrl: 'asset/img/man_editor4-2.png',
                title: Intl.message('manCreateButtonTitle'),
                description: Intl.message('manCreateButtonDesc'),
              ),
            ),
            const SizedBox(height: 36.0),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  Intl.message('editorSelectScreenFooterTitle'),
                  style: const TextStyle(
                    fontSize: 24.0,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  Intl.message('editorSelectScreenFooterDesc'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: Color(0xFF6E6E73),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 36.0),
          ],
        ),
      ),
    );
  }

  void onMenEditorClick(double screenH, BuildContext context) async {
    SharedPreferences pref = ref.read(sharedPreferencesProvider).requireValue;
    await pref.reload();

    final String? date = pref.getString(MEN_EDITOR_DIALOG_DATE_KEY);
    final String language = pref.getString(LANGUAGE_CODE_KEY) ?? ENGLISH;

    final tmpHeight = screenH * 0.55;
    final dialogHeight = GUIDE_DIALOG_MAX_HEIGHT < tmpHeight ? GUIDE_DIALOG_MAX_HEIGHT : tmpHeight;

    if (date == null) {
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return EditorGuideDialog(height: dialogHeight, language: language);
          },
        );
      }
    } else {
      DateTime now = DateTime.now();
      DateTime saved = DateTime.parse(date);
      if (now.difference(saved).inDays > 7 && context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return EditorGuideDialog(height: dialogHeight, language: language);
          },
        );
      } else {
        if(context.mounted) context.push(AlbumScreen.routeName);
      }
    }
  }
}

class EditorAnimationCard extends StatefulWidget {
  final String beforeImgUrl;
  final String afterImgUrl;
  final String title;
  final String description;
  final bool? notLaunch;

  const EditorAnimationCard({
    required this.beforeImgUrl,
    required this.afterImgUrl,
    required this.title,
    required this.description,
    this.notLaunch,
    Key? key,
  }) : super(key: key);

  @override
  State<EditorAnimationCard> createState() => _EditorAnimationCardState();
}

class _EditorAnimationCardState extends State<EditorAnimationCard> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(seconds: 2),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.ease,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return SizedBox(
      width: screenW,
      height: screenW,
      child: Stack(
        children: [
          SizedBox(
            width: screenW,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22.0),
              child: Image.asset(
                widget.beforeImgUrl,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
          SizedBox(
            width: screenW,
            child: FadeTransition(
              opacity: _animation,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22.0),
                child: Image.asset(
                  width: screenW,
                  height: screenW,
                  widget.afterImgUrl,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 24.0,
            right: 24.0,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 24.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        widget.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                          fontSize: 13.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24.0),
              ],
            ),
          ),
          if (widget.notLaunch == true)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22.0),
                color: Colors.black.withOpacity(0.5),
              ),
              child: Center(
                child: Text(
                  Intl.message('editorSelectorCloseButton'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: MID_GREY,
                    fontSize: 24.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CompletePhotoButton extends StatelessWidget {
  const _CompletePhotoButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;

    return Container(
      width: screenW,
      height: 49.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: PRIMARY_BLUE,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                Intl.message('getAIImageFromEditorSelect'),
                style: const TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_right,
              color: Colors.black,
              size: 20.0,
            ),
          ],
        ),
      ),
    );
  }
}
