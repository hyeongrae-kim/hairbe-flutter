import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/component/default_appbar.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/provider/report_provider.dart';
import 'package:hairbe_front/faceshape/model/face_shape_report_history_model.dart';
import 'package:hairbe_front/faceshape/provider/face_shape_report_history_provider.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../common/component/permission_dialog.dart';
import '../../common/const/default_values.dart';

class FaceShapeReportHistoryScreen extends ConsumerWidget {
  const FaceShapeReportHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faceShapeReportHistoryList = ref.watch(faceShapeReportHistoryProvider);
    final screenW = MediaQuery.sizeOf(context).width;

    if (faceShapeReportHistoryList is ModelLoading) {
      return DefaultLayout(
        appbar: defaultAppBar(context: context),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (faceShapeReportHistoryList is ModelError) {
      return ErrorScreen(errorText: faceShapeReportHistoryList.message);
    }

    faceShapeReportHistoryList as Model<List<FaceShapeReportHistoryModel>?>;
    final userHistoryList = faceShapeReportHistoryList.data;

    GACustomEvents.logScreenView(GACustomEvents.userHistoryScreen);

    return DefaultLayout(
      appbar: defaultAppBar(
        context: context,
        title: Intl.message('faceReportHistoryTitle'),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: userHistoryList != null && userHistoryList.isNotEmpty
            ? ListView.separated(
                itemCount: userHistoryList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      ref.read(reportProvider.notifier).getPreviousReport(userHistoryList[index].id);
                      logButtonClick('UserHistoryReportButton');
                      context.push('/analysis_report');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: SizedBox(
                        width: screenW,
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
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        Intl.message('faceReportHistoryEmptyDesc'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32.0),
                    GestureDetector(
                      onTap: () async {
                        var checkStatus = await Permission.camera.status;
                        if (checkStatus.isDenied) {
                          await [Permission.camera].request();
                          bool isCameraAccepted = await Permission.camera.isGranted;
                          if (isCameraAccepted) {
                            if (context.mounted) {
                              context.push('/camera/$CAMERA_TYPE_REPORT');
                            }
                          } else {
                            if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
                          }
                        } else if (checkStatus.isPermanentlyDenied) {
                          if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
                        } else {
                          if (context.mounted) {
                            context.push('/camera/$CAMERA_TYPE_REPORT');
                          }
                        }
                      },
                      child: CustomTextButton(
                        buttonName: Intl.message('faceReportButton'),
                        buttonColor: PRIMARY_BLUE,
                        fontSize: 17.0,
                        width: screenW,
                        height: 68.0,
                        fontColor: Colors.white,
                      ),
                    ),
                  ],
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
}
