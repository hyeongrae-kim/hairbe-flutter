import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/color/hb_color.dart';
import '../ui/size/hb_round.dart';

class UserRecordScreen extends StatefulWidget {
  static String get routeName => '/user_record';

  const UserRecordScreen({super.key});

  @override
  State<UserRecordScreen> createState() => _UserRecordScreenState();
}

class _UserRecordScreenState extends State<UserRecordScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        appBar: _appBar(),
        body: Column(
          children: [
            _tabBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 20.0, left: 15.0, right: 15.0),
                child: TabBarView(
                  children: [
                    _recordListView(),
                    _recordListView(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _appBar() {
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

  Widget _recordListView() {
    return RefreshIndicator(
      color: HbColor.primaryColor,
      strokeWidth: 3.0,
      onRefresh: () async {
        /// Todo: data fetch
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemBuilder: (BuildContext context, int index) {
          return _recordCard();
        },
        separatorBuilder: (BuildContext context, int index) {
          return const SizedBox(height: 10.0);
        },
        itemCount: 5,
      ),
    );
  }

  Widget _recordCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5.0),
      child: Container(
        decoration: BoxDecoration(
          color: HbColor.midGrey,
          borderRadius: HbRound.borderRadiusXl,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5.0,
              spreadRadius: 0.0,
              offset: const Offset(2, 5),
            ),
          ],
        ),
        width: double.infinity,
        height: 180.0,
      ),
    );
  }
}
