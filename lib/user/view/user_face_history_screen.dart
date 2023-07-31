import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/provider/report_provider.dart';
import 'package:hairbe_front/faceshape/view/analysis_report_screen.dart';
import 'package:hairbe_front/user/model/user_face_history_model.dart';
import 'package:hairbe_front/user/provider/user_history_provider.dart';

class UserFaceHistoryScreen extends ConsumerWidget {
  const UserFaceHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(userHistoryProvider);

    if (data is ModelLoading) {
      return DefaultLayout(
        appbar: renderAppBar(context),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (data is ModelError) {
      return ErrorScreen(errorText: data.message);
    }

    data as Model<List<UserFaceHistoryModel>?>;
    final userHistoryList = data.data;

    logScreenView('UserHistoryScreen');

    return DefaultLayout(
      appbar: renderAppBar(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: userHistoryList != null && userHistoryList.isNotEmpty
            ? ListView.separated(
                itemCount: userHistoryList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      logButtonClick('UserHistoryReportButton');

                      /// Todo delete
                      gaEvent('UserHistoryButton', null);
                      ref.read(reportProvider.notifier).getPreviousReport(userHistoryList[index].id);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return const AnalysisReportScreen(isCreateReport: false);
                          },
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width,
                        height: 68,
                        child: Row(
                          children: [
                            renderImage(userHistoryList[index].imgUrl),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                userHistoryList[index].title,
                                style: const TextStyle(
                                  fontSize: 17.0,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_right,
                              size: 24.0,
                              color: DARK_GREY,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                separatorBuilder: (BuildContext context, int index) => const Divider(
                  color: DARK_GREY,
                ),
              )
            : const Center(
                child: Text(
                  '데이터가 존재하지 않습니다.',
                  style: TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
      ),
    );
  }

  Widget renderImage(String? imgUrl) {
    if (imgUrl == null) {
      return Container(
        width: 44,
        height: 44,
        color: DARK_GREY,
      );
    } else {
      return SizedBox(
        width: 44,
        height: 44,
        child: Image.asset(
          'asset/img/report_faceshape_img/$imgUrl',
          fit: BoxFit.fitHeight,
        ),
      );
    }
  }

  AppBar renderAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      title: const Text(
        '얼굴형 검사 결과 ',
        style: TextStyle(
          color: Colors.black,
          fontSize: 17.0,
          fontWeight: FontWeight.w500,
        ),
      ),
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(
          Icons.arrow_back_ios_outlined,
          color: Colors.black,
        ),
      ),
    );
  }
}
