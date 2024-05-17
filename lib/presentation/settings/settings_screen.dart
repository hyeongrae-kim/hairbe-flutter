import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatelessWidget {
  static String get routeName => "/settings_screen";

  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(context),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: ListView(
          children: [
            ListTile(
              title: Text('내 정보 확인', style: HbTypos.listTileTextStyle),
              trailing: Icon(Icons.keyboard_arrow_right, color: HbColor.midGrey),
              contentPadding: EdgeInsets.zero,
            ),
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
              child: ListTile(
                title: Text('문의하기', style: HbTypos.listTileTextStyle),
                trailing: Icon(Icons.keyboard_arrow_right, color: HbColor.midGrey),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            ListTile(
              title: Text('이용약관', style: HbTypos.listTileTextStyle),
              trailing: Icon(Icons.keyboard_arrow_right, color: HbColor.midGrey),
              contentPadding: EdgeInsets.zero,
            ),
            ListTile(
              title: Text('개인정보 처리방침', style: HbTypos.listTileTextStyle),
              trailing: Icon(Icons.keyboard_arrow_right, color: HbColor.midGrey),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
        centerTitle: true,
        surfaceTintColor: Colors.white,
        title: Text(
          '설정',
          style: HbTypos.appBarTitleTextStyle,
        ),
        leading: GestureDetector(
            onTap: () => context.pop(),
            child: Icon(
              Icons.close,
              size: HbSize.appBarIcon.size,
              color: Colors.black,
            )));
  }
}
