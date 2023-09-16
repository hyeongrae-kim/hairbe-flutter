import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/init_agree_dialog.dart';
import 'package:hairbe_front/common/component/update_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/utills/fcm_get_editor_result.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/home_screen.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../haireditor/provider/hair_editor_result_path_provider.dart';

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
  }

  void _handleForegroundMessage(RemoteMessage message) async {
    final data = message.data;
    String? type = data['type'];
    if(type=='editor'){
      String? imgUrl = data['img_url'];
      if(imgUrl==null){
        return;
      }
      await getEditorResult(imgUrl);
      Directory dir = await getApplicationDocumentsDirectory();
      String path = '${dir.path}/ResultImages/resultImg.png';
      ref.read(hairEditorResultPathProvider.notifier).update((state) => path);
    }
  }

  @override
  void initState() {
    super.initState();
    logScreenView('HomeScreen');

    /// FCM Message control settings
    setupInteractedMessage();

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

  void tabListener() {
    setState(() {
      index = controller.index;
    });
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
