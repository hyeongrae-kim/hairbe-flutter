import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/component/permission_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/utills/camera_and_photo_utils.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/haireditor/component/circle_button.dart';
import 'package:hairbe_front/haireditor/component/save_complete_dialog.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_state_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_wait_rank_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_process_text_provider.dart';
import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';
import 'package:hairbe_front/haireditor/view/women_editor_screen.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class EditorResultScreen extends ConsumerStatefulWidget {
  static String get routeName => '/edit_result';

  const EditorResultScreen({super.key});

  @override
  ConsumerState<EditorResultScreen> createState() => _EditorResultScreenState();
}

class _EditorResultScreenState extends ConsumerState<EditorResultScreen> with WidgetsBindingObserver{
  Timer? _timer;
  int percentage = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    GACustomEvents.logScreenView('EditorResultLoadingScreen');
    WidgetsBinding.instance.addObserver(this);
    setLoadingIndicator();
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
    super.dispose();
    _timer?.cancel();
  }

  void setLoadingIndicator() async {
    int? waitRank = ref.read(hairEditorWaitRankProvider);
    HairEditorState hairEditorState = ref.read(hairEditorStateProvider);
    if (waitRank == null || hairEditorState != HairEditorState.loading) return;

    final double intervalTime = waitRank * 1000 / 100;
    _timer = Timer.periodic(Duration(milliseconds: intervalTime.toInt()), (timer) {
      if (ref.read(hairEditorStateProvider) == HairEditorState.complete) {
        percentage = 100;
        _timer?.cancel();
      } else if (percentage < 99) {
        percentage += 1;
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);
    final double screenW = MediaQuery.sizeOf(context).width;
    final double screenH = MediaQuery.sizeOf(context).height;
    final double spaces = MediaQuery.paddingOf(context).vertical + AppBar().preferredSize.height;
    final double bottomH = screenH - (screenW + spaces);

    if (hairEditorState == HairEditorState.complete) {
      ref.read(hairEditorRepositoryImplProvider).removeEditorImageLocalValues();
      GACustomEvents.logScreenView('EditorGetResultScreen');
    } else if(hairEditorState == HairEditorState.error){
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showErrorDialog(context, Intl.message('errorMsgImageProcess'));
      });
      GACustomEvents.logScreenView('EditorGetErrorScreen');
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: _appbar(hairEditorState),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: screenW,
              height: screenW,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: _beforeImage()),
                  Positioned.fill(child: _afterImage(hairEditorState)),
                  Positioned.fill(child: _loadingIndicator(hairEditorState)),
                ],
              ),
            ),
            if (hairEditorState == HairEditorState.complete)
              SizedBox(
                height: bottomH,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _completeStateButton(),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  AppBar _appbar(HairEditorState hairEditorState) {
    return AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: GestureDetector(
            onTap: _onPopTab,
            child: Icon(
              hairEditorState == HairEditorState.loading ? Icons.home_filled : Icons.arrow_back_ios_outlined,
              color: Colors.black,
              size: 24.0,
            )));
  }

  Widget _beforeImage() {
    String? beforeImagePath = ref.read(hairEditorRepositoryImplProvider).getBeforeImagePath();
    if (beforeImagePath == null || !File(beforeImagePath).existsSync()) {
      return Container(color: MID_GREY);
    }
    return Image.file(
      File(beforeImagePath),
      fit: BoxFit.fitWidth,
    );
  }

  Widget _afterImage(HairEditorState hairEditorState) {
    String resultImagePath = ref.read(hairEditorRepositoryImplProvider).getResultImagePath();
    if (hairEditorState == HairEditorState.complete && File(resultImagePath).existsSync()) {
      return AnimatedOpacity(
        opacity: 1.0,
        duration: const Duration(milliseconds: 1250),
        child: Image.file(
          File(resultImagePath),
          fit: BoxFit.fitWidth,
        ),
      );
    }
    return Container(color: Colors.transparent);
  }

  Widget _loadingIndicator(HairEditorState hairEditorState) {
    final String processText = ref.watch(imageProcessTextProvider);

    return AnimatedOpacity(
        opacity: hairEditorState == HairEditorState.loading ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 500),
        child: Container(
            color: Colors.black.withOpacity(0.5),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          value: percentage / 100,
                          strokeWidth: 10,
                        ),
                      ),
                      const SizedBox(height: 15.0),
                      Text(
                        processText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${percentage.toString()}%',
                        style: const TextStyle(
                          fontSize: 17.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 15.0),
                      const Text('',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.0,
                            fontWeight: FontWeight.w400,
                          )),
                    ],
                  ),
                ),
              ],
            )));
  }

  Widget _completeStateButton() {
    final double screenW = MediaQuery.sizeOf(context).width;
    final double buttonSize = screenW / 3.5;
    final double iconSize = buttonSize / 2.5;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: _onShareTab,
          child: CircleButton(
            buttonSize: buttonSize,
            buttonColor: LIGHT_GREY,
            iconSize: iconSize,
            iconColor: Colors.black,
            icon: Icons.link_rounded,
            buttonName: Intl.message('shareButton'),
            buttonNameColor: Colors.black,
          ),
        ),
        GestureDetector(
          onTap: _onSaveTab,
          child: CircleButton(
            buttonSize: buttonSize,
            buttonColor: PRIMARY_BLUE,
            iconSize: iconSize,
            iconColor: Colors.white,
            icon: Icons.save_alt_rounded,
            buttonName: Intl.message('saveButton'),
            buttonNameColor: Colors.black,
          ),
        ),
      ],
    );
  }

  void _onPopTab() {
    HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);
    final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
    if (hairEditorState == HairEditorState.loading) {
      for (var i = length; i > 0; i--) {
        String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
        if (routeName != '/editor') {
          context.pop();
        } else {
          break;
        }
      }
    } else {
      ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
      for (var i = length; i > 0; i--) {
        String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
        if (routeName != '/hair_editor' && routeName != '/' && routeName != WomenEditorScreen.routeName && GoRouter.of(context).canPop()) {
          context.pop();
        } else {
          break;
        }
      }
    }
  }

  void _onSaveTab() async {
    if(_saving) return;
    setState(() {
      _saving = true;
    });
    final bool granted = await ref.read(cameraAndPhotoUtilsProvider).processAlbumPermission();
    String path = ref.read(hairEditorRepositoryImplProvider).getResultImagePath();
    if(granted){
      Uint8List imageBytes = File(path).readAsBytesSync();
      final result = await ImageGallerySaver.saveImage(imageBytes, quality: 100);
      if (mounted) showSaveCompleteDialog(context, result['isSuccess']);
    } else{
      if (mounted) showPermissionDialog(context, Intl.message('photoSaveAccessRightsDesc'));
    }
    setState(() {
      _saving = false;
    });
  }

  void _onShareTab() {
    GACustomEvents.logButtonClick('AIImageShareButton');
    String path = ref.read(hairEditorRepositoryImplProvider).getResultImagePath();
    XFile file = XFile(path);
    Share.shareXFiles([file]);
  }
}