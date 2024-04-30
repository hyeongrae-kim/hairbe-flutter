import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/user/user_editor_record_screen.dart';
import 'package:hairbe_front/presentation/user/user_report_record_screen.dart';

import '../ui/color/hb_color.dart';

class UserRecordScreen extends StatelessWidget {
  static String get routeName => '/user_record';

  const UserRecordScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        appBar: _appBar(context),
        body: Column(
          children: [
            _tabBar(),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 20.0, left: 20.0, right: 20.0),
                child: TabBarView(
                  children: [
                    UserEditorRecordScreen(),
                    UserReportRecordScreen(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      title: const Text(
        '내 기록',
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 24.0,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _tabBar() {
    const List<String> tabTextList = ['AI 헤어생성', '얼굴형 분석'];

    return TabBar(
      tabs: tabTextList.map((text) => Tab(text: text)).toList(),
      isScrollable: false,
      indicatorColor: Colors.black,
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: Colors.black,
      labelStyle: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelColor: Colors.black,
      unselectedLabelStyle: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w300,
      ),
      dividerColor: HbColor.midGrey,
    );
  }
}
