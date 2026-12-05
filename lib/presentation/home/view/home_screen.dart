import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/core/notification/notification_service.dart';
import 'package:hairbe_front/core/notification/outbound_route_service.dart';
import 'package:hairbe_front/presentation/home/component/editor_route_btn.dart';
import 'package:hairbe_front/presentation/home/component/report_route_btn.dart';
import 'package:hairbe_front/presentation/settings/view/settings_screen.dart';
import 'package:hairbe_front/presentation/ui/calculate_widget_size_util.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:hairbe_front/presentation/user/provider/user_editor_record_provider.dart';
import 'package:hairbe_front/presentation/user/view/user_record_screen.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(outboundRouteProvider).initializeOutboundRoute();
      ref.read(notificationProvider).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    // 홈 화면이 떠 있는 동안 알림 관련 서비스를 구독 상태로 유지
    ref.watch(outboundRouteProvider);
    ref.watch(notificationProvider);

    final double screenW = MediaQuery.sizeOf(context).width;
    final double screenH = MediaQuery.sizeOf(context).height;
    final double appBarHeight = kToolbarHeight + max(MediaQuery.of(context).systemGestureInsets.top, MediaQuery.of(context).viewPadding.top);
    final double footerHeight = MediaQuery.of(context).padding.bottom +
        CalculateWidgetSizeUtil.calOneLineTextHeight(
            text: '${Intl.message('reviewButton')} | ${Intl.message('privacyButton')}', style: HbTypos.homeFooterMainTextStyle) +
        CalculateWidgetSizeUtil.calOneLineTextHeight(text: Intl.message('termsButton'), style: HbTypos.homeFooterSubTextStyle) +
        10;
    final double buttonW = screenW - HbSize.screenHorizontalPad.size * 2;
    final double buttonH = (screenH - appBarHeight - footerHeight - 20 - 20 - 10 - 10) / 2;

    return Scaffold(
      appBar: _appBar(),
      body: PopScope(
        canPop: false,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size, vertical: 0),
            child: ListView(
              children: [
                const SizedBox(height: 10.0),
                EditorRouteButton(buttonW: buttonW, buttonH: buttonH),
                const SizedBox(height: 20.0),
                ReportRouteButton(buttonW: buttonW, buttonH: buttonH),
                const SizedBox(height: 20.0),
                _footer(),
                const SizedBox(height: 10.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      title: const Text(
        ' HAIRBE',
        style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.w700, letterSpacing: -1),
      ),
      actions: [
        GestureDetector(
            onTap: () {
              if (ref.read(userEditorRecordProvider).hasValue) ref.read(userEditorRecordProvider.notifier).reloadData();
              context.push(UserRecordScreen.routeName);
            },
            child: Padding(
              padding: EdgeInsets.only(right: HbSize.screenHorizontalPad.size),
              child: const Text(
                'MY',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17.0, letterSpacing: -1),
              ),
            ))
      ],
      leading: GestureDetector(
          onTap: () => context.push(SettingsScreen.routeName),
          child: Padding(
            padding: EdgeInsets.only(left: HbSize.screenHorizontalPad.size - 10),
            child: const Icon(Icons.menu_rounded, size: 24.0),
          )),
    );
  }

  Widget _footer() {
    return Column(
      children: [
        GestureDetector(
          onTap: () async => await _onOutsideLinkTab('https://pf.kakao.com/_eDqxhG/chat'),
          child: Text(
            Intl.message('reviewButton'),
            textAlign: TextAlign.center,
            style: HbTypos.homeFooterMainTextStyle,
          ),
        ),
        const SizedBox(height: 10.0),
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => context.push('/terms'),
                child: Text(Intl.message('termsButton'), style: HbTypos.homeFooterSubTextStyle),
              ),
              const SizedBox(width: 10.0),
              Text('|', style: HbTypos.homeFooterSubTextStyle),
              const SizedBox(width: 10.0),
              GestureDetector(
                onTap: () async {
                  final String language = Platform.localeName.split('_')[0];
                  final String link = language == KOREAN
                      ? 'https://hairbe-privacyagreement.oopy.io/'
                      : 'https://joyous-almandine-6a1.notion.site/HairBe-Privacy-Policy-ea15432043234b038588897b791e32b6?pvs=4';
                  await _onOutsideLinkTab(link);
                },
                child: Text(Intl.message('privacyButton'), style: HbTypos.homeFooterSubTextStyle),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _onOutsideLinkTab(String link) async {
    final Uri uri = Uri.parse(link);

    if (await canLaunchUrl(uri)) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        showDialog(context: context, builder: (context) => const HbErrorDialog(errorType: '웹 사이트 연결 불가', errorText: '외부 웹사이드트로 이동 중,\n오류가 발생하였습니다.'));
      }
    }
  }
}
