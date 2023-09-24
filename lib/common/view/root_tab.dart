import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/init_agree_dialog.dart';
import 'package:hairbe_front/common/component/update_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/download_and_save_img.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/home_screen.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../haireditor/provider/hair_editor_state_provider.dart';
import '../../haireditor/utills/check_editor_state.dart';
import '../../haireditor/view/edit_result_screen.dart';

class RootTab extends ConsumerStatefulWidget {
  final bool? isForceUpdate;

  const RootTab({
    required this.isForceUpdate,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<RootTab> createState() => _RootTabState();
}

class _RootTabState extends ConsumerState<RootTab> with SingleTickerProviderStateMixin {
  late TabController controller;
  int index = 0;

  Future<void> setupInteractedMessage() async {
    /// 포그라운드 상태에서 메시지 핸들링
    FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) async {
        _handleForegroundMessage(message);
      },
    );

    /// FCM message 눌렀을 때 처리
    FirebaseMessaging.onMessageOpenedApp.listen(_movePage);
  }

  void _movePage(RemoteMessage message) async {
    if (message.data['type'] == 'editor') {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String? imgName = prefs.getString('image_name');
      bool? updated = prefs.getBool('image_updated');
      if(imgName!=null && updated!=null && updated){
        ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
        if (context.mounted && ModalRoute.of(context)?.settings.name != '/edit_result') {
          Navigator.of(context).pushNamed('edit_result');
        }
      }
    }
  }

  void _handleForegroundMessage(RemoteMessage message) async {
    final data = message.data;
    String? type = data['type'];
    String? title = message.notification?.title;
    if (type == 'editor') {
      String? imgUrl = data['img_url'];
      if (imgUrl == null || title != null) {
        return;
      }

      final Directory dir = await getApplicationDocumentsDirectory();
      final SharedPreferences pref = await SharedPreferences.getInstance();
      String dirPath = '${dir.path}/ResultImages';
      String imgPath = '${dir.path}/ResultImages/resultImg.png';
      bool saveImg = await downloadAndSaveImg(
        imgUrl: imgUrl,
        dirPath: dirPath,
        imgPath: imgPath,
        isResult: true,
      );

      if (saveImg) {
        ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
      } else {
        /// 이미지 저장 과정에서 에러가 발생한 경우
        /// 일단 사람들이 사용가능하게 만들어놓자
        ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
        await pref.remove('image_name');
        await pref.remove('image_updated');
        await pref.remove('part');
      }
    }
  }

  void storageInit() async {
    try{
      final prefs = await SharedPreferences.getInstance();
      final tmpDir = await getTemporaryDirectory();
      final appDir = await getApplicationDocumentsDirectory();

      ref.read(prefProvider.notifier).update((state) => prefs);
      ref.read(tempDirPathProvider.notifier).update((state) => tmpDir.path);
      ref.read(appDirPathProvider.notifier).update((state) => appDir.path);
      checkEditorState(ref);
    } catch(e){
      ref.read(prefProvider.notifier).update((state) => null);
      ref.read(tempDirPathProvider.notifier).update((state) => null);
      ref.read(appDirPathProvider.notifier).update((state) => null);
    }
  }

  void tabListener() {
    setState(() {
      index = controller.index;
    });
  }

  @override
  void initState() {
    super.initState();
    logScreenView('HomeScreen');
    /// Storage Provider Init
    storageInit();
    /// FCM Message control 초기화
    setupInteractedMessage();
    /// Tab bar 컨트롤러 초기화
    controller = TabController(
      length: 1,
      vsync: this,
    );
    controller.addListener(tabListener);
  }

  @override
  void dispose() {
    controller.removeListener(tabListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isForceUpdate != null) {
      return UpdateDialog(isForceUpdate: widget.isForceUpdate!);
    }

    final resp = ref.watch(userProvider);

    if (resp is ModelLoading) {
      return const DefaultLayout(
        backgroundColor: PRIMARY_BLUE,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (resp is ModelError) {
      if (resp.message == 'First Login') {
        return const InitAgreeDialog();
      } else {
        return ErrorScreen(
          errorText: resp.message,
          offPageMove: true,
        );
      }
    }

    return DefaultLayout(
      appbar: renderAppBar(),
      // bottomNavigationBar:
      backgroundColor: const Color(0xFFF3F3F3),
      child: SafeArea(
        top: false,
        child: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          controller: controller,
          children: const [
            HomeScreen(),
          ],
        ),
      ),
    );
  }

  AppBar renderAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF3F3F3),
      centerTitle: false,
      elevation: 0,
      title: const Padding(
        padding: EdgeInsets.only(left: 13.0),
        child: Text(
          'HairBe',
          style: TextStyle(
            fontSize: 24.0,
            fontWeight: FontWeight.w500,
            fontFamily: 'Inder',
          ),
        ),
      ),
      foregroundColor: Colors.black,
    );
  }

  BottomNavigationBar bottomNavigationBar() {
    return BottomNavigationBar(
      selectedItemColor: PRIMARY_BLUE,
      unselectedItemColor: Colors.black,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      type: BottomNavigationBarType.fixed,
      onTap: (int index) {
        controller.animateTo(index);
      },
      currentIndex: index,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outlined),
          label: '프로필',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          label: '미용실',
        ),
      ],
    );
  }
}
