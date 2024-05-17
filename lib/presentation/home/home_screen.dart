import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/core/notification/notification_service.dart';
import 'package:hairbe_front/core/notification/outbound_route_service.dart';
import 'package:hairbe_front/presentation/home/component/editor_route_btn.dart';
import 'package:hairbe_front/presentation/home/component/report_route_btn.dart';
import 'package:hairbe_front/presentation/settings/settings_screen.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/user/user_editor_record_provider.dart';
import 'package:hairbe_front/presentation/user/user_record_screen.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _scale = 0.9;
    });
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _scale = 1.0;
    });
  }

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
    final outboundRouteService = ref.watch(outboundRouteProvider);
    final notificationSubscribe = ref.watch(notificationProvider);

    return Scaffold(
      appBar: _appBar(),
      body: PopScope(
        canPop: false,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
          children: [
            const SizedBox(height: 10.0),
            const EditorRouteButton(),
            const SizedBox(height: 20.0),
            const ReportRouteButton(),
            const SizedBox(height: 20.0),
            GestureDetector(
              onTap: () async {
                final Uri url = Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
                if (await canLaunchUrl(url)) {
                  launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    showDialog(
                        context: context,
                        builder: (context) => const HbErrorDialog(errorType: '웹 사이트 연결 불가', errorText: '외부 웹사이드트로 이동 중,\n오류가 발생하였습니다.'));
                  }
                }
              },
              child: Text(
                Intl.message('reviewButton'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 10.0),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      context.push('/terms');
                    },
                    child: Text(
                      Intl.message('termsButton'),
                      style: const TextStyle(fontSize: 10.0),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  const Text(
                    '|',
                    style: TextStyle(fontSize: 10.0),
                  ),
                  const SizedBox(width: 10.0),
                  GestureDetector(
                    onTap: () {
                      try {
                        final String language = Platform.localeName.split('_')[0];
                        final String link = language == KOREAN
                            ? 'https://hairbe-privacyagreement.oopy.io/'
                            : 'https://joyous-almandine-6a1.notion.site/HairBe-Privacy-Policy-ea15432043234b038588897b791e32b6?pvs=4';

                        final Uri url = Uri.parse(link);
                        launchUrl(url);
                      } catch (e) {
                        showDialog(
                            context: context,
                            builder: (context) => const HbErrorDialog(errorType: '웹 사이트 연결 불가', errorText: '외부 웹사이드트로 이동 중,\n오류가 발생하였습니다.'));
                      }
                    },
                    child: Text(
                      Intl.message('privacyButton'),
                      style: const TextStyle(fontSize: 10.0),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
        'HAIRBE',
        style: TextStyle(
          fontSize: 24.0,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      actions: [
        GestureDetector(
            onTap: () {
              if (ref.read(userEditorRecordProvider).hasValue) ref.read(userEditorRecordProvider.notifier).reloadData();
              context.push(UserRecordScreen.routeName);
            },
            child: Padding(
              padding: EdgeInsets.only(right: HbSize.screenHorizontalPad.size),
              child: const Icon(Icons.my_library_books_rounded, size: 24.0),
            ))
      ],
      leading: GestureDetector(
          onTap: () => context.push(SettingsScreen.routeName),
          child: Padding(
            padding: EdgeInsets.only(left: HbSize.screenHorizontalPad.size),
            child: const Icon(Icons.menu, size: 24.0),
          )),
    );
  }
}
