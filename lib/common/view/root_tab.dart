import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/home_screen.dart';
import 'package:hairbe_front/core/notification/notification_service.dart';
import 'package:hairbe_front/core/notification/outbound_route_service.dart';
import 'package:hairbe_front/faceshape/provider/report_init_provider.dart';
import 'package:hairbe_front/presentation/settings/settings_screen.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

import 'dart:math' as math;

import '../../faceshape/model/face_from_user_model.dart';

class RootTab extends ConsumerStatefulWidget {
  const RootTab({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<RootTab> createState() => _RootTabState();
}

class _RootTabState extends ConsumerState<RootTab> with SingleTickerProviderStateMixin {
  final firstBuildCompleter = Completer<void>();
  late TabController controller;
  int index = 0;

  void reportInit() {
    final bool randBool = math.Random().nextBool();
    Chin randChin = Chin.SQUARE;
    if (randBool) {
      final int index = math.Random().nextInt(3) + 2;
      randChin = Chin.values[index];
    } else {
      final int index = math.Random().nextInt(4);
      randChin = Chin.values[index];
    }
    ref.read(initChin.notifier).update((state) => randChin);
    ref.read(initCheek.notifier).update((state) => randBool);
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
    firstBuildCompleter.future.then((_) {
      reportInit();
    });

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
    if (!firstBuildCompleter.isCompleted) firstBuildCompleter.complete();

    final outboundRouteService = ref.watch(outboundRouteProvider);
    final notificationSubscribe = ref.watch(notificationProvider);

    // 필요한 경우 초기화 메서드 호출
    WidgetsBinding.instance.addPostFrameCallback((_) {
      outboundRouteService.initializeOutboundRoute();
      notificationSubscribe.initialize();
    });

    return PopScope(
      canPop: false,
      child: DefaultLayout(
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
      ),
    );
  }

  AppBar renderAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFFF3F3F3),
      centerTitle: false,
      elevation: 0,
      title: Padding(
        padding: const EdgeInsets.only(left: 13.0),
        child: Text(
          'Hairbe',
          style: TextStyle(
            fontSize: 24.0,
            fontWeight: FontWeight.w500,
            // fontFamily: 'Inder',
          ),
        ),
      ),
      foregroundColor: Colors.black,
      actions: [
        GestureDetector(
          onTap: () => context.push(SettingsScreen.routeName),
          child: Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: Icon(Icons.menu, size: HbSize.appBarIcon.size),
          ),
        ),
      ],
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
