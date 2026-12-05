import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/user/provider/user_editor_record_provider.dart';
import 'package:hairbe_front/presentation/user/view/user_editor_record_screen.dart';
import 'package:hairbe_front/presentation/user/view/user_report_record_screen.dart';

import 'package:hairbe_front/presentation/ui/color/hb_color.dart';

class UserRecordScreen extends ConsumerWidget {
  static String get routeName => '/user_record';

  const UserRecordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorRecord = ref.watch(userEditorRecordProvider);

    editorRecord.whenData((value) {
      if(value.snackBarMessage!=null){
        final snackBar = SnackBar(content: Text(value.snackBarMessage!), backgroundColor: Colors.black);
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    });

    return DefaultTabController(
        initialIndex: 0,
        length: 2,
        child: Scaffold(
            appBar: _appBar(context),
            body: Column(children: [
              _tabBar(),
              Expanded(
                  child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
                      child: const TabBarView(children: [
                        UserEditorRecordScreen(),
                        UserReportRecordScreen(),
                      ])))
            ])));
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
      centerTitle: true,
      leading: GestureDetector(
        onTap: () {
          context.pop();
        },
        child: Icon(
          Icons.close,
          size: HbSize.appBarIcon.size,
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
      overlayColor: const MaterialStatePropertyAll(Colors.transparent),
      labelColor: Colors.black,
      labelStyle: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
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
