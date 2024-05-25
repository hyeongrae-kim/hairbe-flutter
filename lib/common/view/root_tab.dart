import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/home_screen.dart';
import 'package:hairbe_front/core/notification/notification_service.dart';
import 'package:hairbe_front/core/notification/outbound_route_service.dart';
import 'package:hairbe_front/faceshape/provider/report_init_provider.dart';
import 'dart:math' as math;

import '../../faceshape/model/face_from_user_model.dart';

class RootTab extends ConsumerStatefulWidget {
  const RootTab({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<RootTab> createState() => _RootTabState();
}

class _RootTabState extends ConsumerState<RootTab> {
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

  @override
  void initState() {
    super.initState();
    GACustomEvents.logScreenView('HomeScreen');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      reportInit();
      ref.read(notificationProvider).initialize();
      ref.read(outboundRouteProvider).initializeOutboundRoute();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: DefaultLayout(
        appbar: renderAppBar(),
        backgroundColor: const Color(0xFFF3F3F3),
        child: const SafeArea(
          top: false,
          child: HomeScreen(),
        ),
      ),
    );
  }

  AppBar renderAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFFF3F3F3),
      surfaceTintColor: const Color(0xFFF3F3F3),
      centerTitle: false,
      elevation: 0,
      title: const Padding(
        padding: EdgeInsets.only(left: 13.0),
        child: Text(
          'HairBe',
          style: TextStyle(
            // letterSpacing: ,
            fontSize: 24.0,
            fontWeight: FontWeight.w500,
            fontFamily: 'Inder',
          ),
        ),
      ),
      foregroundColor: Colors.black,
    );
  }
}
