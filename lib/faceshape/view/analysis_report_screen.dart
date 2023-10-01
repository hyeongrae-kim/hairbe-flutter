import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/root_tab.dart';
import 'package:hairbe_front/faceshape/component/analysis_photo_dialog.dart';
import 'package:hairbe_front/faceshape/component/custom_dashed_line_paint.dart';
import 'package:hairbe_front/faceshape/component/report_paragraph.dart';
import 'package:hairbe_front/faceshape/model/face_report_data_model.dart';
import 'package:hairbe_front/faceshape/provider/face_analysis_provider.dart';
import 'package:hairbe_front/faceshape/provider/report_provider.dart';
import 'package:hairbe_front/faceshape/view/hairpick_screen.dart';
import 'package:share_plus/share_plus.dart';

class AnalysisReportScreen extends ConsumerWidget {
  final bool isCreateReport;

  const AnalysisReportScreen({
    required this.isCreateReport,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    final data = ref.watch(reportProvider);
    final face = ref.watch(faceAnalysisProvider);

    /// report create 시 face photo 분석 후 report가 검사되어야함
    if (isCreateReport) {
      if (face is ModelError) {
        return ErrorScreen(
          errorText: face.message,
          goHomeScreen: true,
        );
      } else if (face is ModelLoading) {
        return const DefaultLayout(
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      }
    }

    if (data is ModelLoading) {
      return const DefaultLayout(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (data is ModelError) {
      return ErrorScreen(
        errorText: data.message,
        goHomeScreen: true,
      );
    }


    data as Model<FaceReportDataModel?>;
    final report = data.data;
    if (report == null) {
      return const ErrorScreen(
        errorText: '서버에 문제가 발생했어요.',
        goHomeScreen: true,
      );
    }

    logScreenView('FaceReportScreen');
    // FaceReportDataModel dummyModel = FaceReportDataModel.fromJson(dummyData);
    // final dummyReport = dummyModel;

    final faceShapeReport = report.faceShapeReportDto;
    final faceRatioReport = report.faceRatioReportDto;
    final faceFeatureReport = report.faceEyesReportDto;
    final faceTempleReport = report.faceTempleReportDto;
    final facePhiltrmReport = report.facePhiltrumReportDto;
    final recommendedStyles = report.recommendedStylesDto;
    final stylesToAvoid = report.stylesToAvoidDto;
    final faceAnalysisId = report.faceAnalysisId;

    // final faceShapeReport = dummyReport.faceShapeReportDto;
    // final faceRatioReport = dummyReport.faceRatioReportDto;
    // final faceFeatureReport = dummyReport.faceEyesReportDto;
    // final faceTempleReport = dummyReport.faceTempleReportDto;
    // final facePhiltrmReport = dummyReport.facePhiltrumReportDto;
    // final recommendedStyles = dummyReport.recommendedStylesDto;
    // final stylesToAvoid = dummyReport.stylesToAvoidDto;
    // final faceAnalysisId = dummyReport.faceAnalysisId;

    final String webLink =
        'https://hairbe.netlify.app/?faceShape=${faceShapeReport.faceLengthType}-${faceShapeReport.faceShapeType}';

    /// recommended Style: effectedBy 없는경우 걸러내기
    List<SelectedStyleModel> recommendedStylesList = [];
    List<SelectedStyleModel> tmp = [
      recommendedStyles.length,
      recommendedStyles.bang,
      recommendedStyles.layered,
      recommendedStyles.perm
    ];
    for (final selectedStyle in tmp) {
      if (selectedStyle.effectedBy != null &&
          selectedStyle.effectedBy!.isNotEmpty) {
        recommendedStylesList.add(selectedStyle);
      }
    }

    /// avoid Style: effectedBy 없는경우 걸러내기
    List<SelectedStyleModel> avoidStyles = [];
    List<SelectedStyleModel> tmp2 = [
      stylesToAvoid.worst,
      stylesToAvoid.secondWorst
    ];
    for (final selectedStyle in tmp2) {
      if (selectedStyle.effectedBy != null) {
        avoidStyles.add(selectedStyle);
      }
    }

    return DefaultLayout(
      child: SafeArea(
        bottom: false,
        top: true,
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.zero,
              children: [
                renderMainImage(faceShapeReport.imgUrl),
                RenderFaceShapeReport(
                  faceShapeReport: faceShapeReport,
                  isCreateReport: isCreateReport,
                  faceAnalysisId: faceAnalysisId,
                  webLink: webLink,
                ),
                const SizedBox(height: 48),
                const RenderDashedLine(),
                const SizedBox(height: 48),
                RenderFaceRatioReport(faceRatioReport: faceRatioReport),
                RenderFaceDetailReport(
                  faceFeatureReport: faceFeatureReport,
                  faceTempleReport: faceTempleReport,
                  facePhiltrmReport: facePhiltrmReport,
                ),
                const SizedBox(height: 48.0),
                Container(
                  color: LIGHT_GREY,
                  width: screenW,
                  height: 16.0,
                ),
                const SizedBox(height: 48.0),
                if (recommendedStylesList.isNotEmpty &&
                    recommendedStylesList.length <= 4)
                  RenderRecommendedStyleReport(
                      recommendedStylesList: recommendedStylesList),
                if (avoidStyles.isNotEmpty && avoidStyles.length <= 2)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      children: [
                        Divider(
                          color: DARK_GREY,
                        ),
                        SizedBox(height: 12.0),
                      ],
                    ),
                  ),
                if (avoidStyles.isNotEmpty && avoidStyles.length <= 2)
                  RenderAvoidStyleReport(avoidStyles: avoidStyles),
              ],
            ),

            /// go home button
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: () {
                  if (isCreateReport == false) {
                    Navigator.of(context).pop();
                  } else {
                    // Navigator.popUntil(
                    //   context,
                    //       (route) => route.isFirst,
                    // );
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (BuildContext context) => const RootTab(isForceUpdate: null,)),
                        (route) => false);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(4.0),
                  decoration: const BoxDecoration(
                    color: LIGHT_GREY,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.black,
                    size: 20.0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget renderMainImage(String? imgUrl) {
    if (imgUrl == null) {
      return Container(
        height: 255,
        color: DARK_GREY,
      );
    }
    return SizedBox(
      height: 255,
      child: Image.asset(
        'asset/img/report_faceshape_img/$imgUrl',
        fit: BoxFit.fitWidth,
      ),
    );
  }
}

class RenderFaceShapeReport extends ConsumerWidget {
  final FaceShapeReportModel faceShapeReport;
  final bool isCreateReport;
  final int faceAnalysisId;
  final String webLink;

  const RenderFaceShapeReport({
    required this.faceShapeReport,
    required this.isCreateReport,
    required this.faceAnalysisId,
    required this.webLink,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        children: [
          const SizedBox(height: 24),
          ReportParagraph(
            /// Todo delete
            paragraph: faceShapeReport.prefix ?? 'NULL',
            fontSize: 24.0,
            defaultFontWeight: FontWeight.w700,
            isMain: true,
          ),
          ReportParagraph(
            /// Todo delete
            paragraph: faceShapeReport.name ?? 'NULL',
            fontSize: 38.0,
            defaultFontWeight: FontWeight.w700,
          ),
          const SizedBox(height: 32),
          ReportParagraph(
            /// Todo delete
            paragraph: faceShapeReport.description ?? 'NULL',
            fontSize: 15.0,
            defaultFontWeight: FontWeight.w400,
          ),
          const SizedBox(height: 24.0),
          GestureDetector(
            onTap: () {
              logButtonClick('FaceAnalysisPhotoButton');
              if (isCreateReport == false) {
                ref
                    .read(faceAnalysisProvider.notifier)
                    .getFaceAnalysisPhoto(faceAnalysisId);
              }
              showDialog(
                context: context,
                builder: (context) {
                  return const AnalysisPhotoDialog();
                },
              );
            },
            child:
                const ReportButton(isMainButton: true, title: '분석한 얼굴 사진 보기'),
          ),
          const SizedBox(height: 10.0),
          GestureDetector(
            onTap: () {
              if (faceShapeReport.faceLengthType != null &&
                  faceShapeReport.faceLengthType!.isNotEmpty) {
                if (faceShapeReport.faceShapeType != null &&
                    faceShapeReport.faceShapeType!.isNotEmpty) {
                  Share.share(webLink);

                  logButtonClick('ShareReportButton');
                }
              }
            },
            child: const ReportButton(isMainButton: false, title: '결과 공유 하기'),
          ),
        ],
      ),
    );
  }
}

class RenderFaceRatioReport extends StatelessWidget {
  final FaceDetailReportModel faceRatioReport;

  const RenderFaceRatioReport({
    required this.faceRatioReport,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportParagraph(
            /// Todo delete
            paragraph: faceRatioReport.title ?? 'NULL',
            fontSize: 24.0,
            defaultFontWeight: FontWeight.w700,
          ),
          const SizedBox(height: 10),
          renderImage(faceRatioReport.imgUrl, screenW),
          const SizedBox(height: 10),
          ReportParagraph(
            /// Todo delete
            paragraph: faceRatioReport.description ?? 'NULL',
            fontSize: 15.0,
            defaultFontWeight: FontWeight.w400,
          ),
          const SizedBox(height: 24),
          const Divider(
            color: DARK_GREY,
            height: 1.0,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget renderImage(String? imgUrl, double screenW) {
    if (imgUrl == null) {
      return Container(
        color: DARK_GREY,
        width: screenW,
        height: 200,
      );
    }
    return SizedBox(
      width: screenW,
      height: 200,
      child: Image.asset(
        'asset/img/report_faceshapedetail_img/$imgUrl',
        fit: BoxFit.fitWidth,
      ),
    );
  }
}

class RenderFaceDetailReport extends StatelessWidget {
  final FaceDetailReportModel faceFeatureReport;
  final FaceDetailReportModel faceTempleReport;
  final FaceDetailReportModel facePhiltrmReport;

  const RenderFaceDetailReport({
    required this.faceFeatureReport,
    required this.faceTempleReport,
    required this.facePhiltrmReport,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;
    const paddingVal = 32.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: paddingVal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportParagraph(
            /// Todo delete
            paragraph: faceFeatureReport.title ?? 'NULL',
            fontSize: 24.0,
            defaultFontWeight: FontWeight.w700,
          ),
          const SizedBox(height: 10.0),
          Row(
            children: [
              Column(
                children: [
                  renderImage(
                    faceFeatureReport.imgUrl,
                    screenW,
                    paddingVal,
                  ),
                  const SizedBox(height: 10.0),
                  renderImage(
                    faceTempleReport.imgUrl,
                    screenW,
                    paddingVal,
                  ),
                ],
              ),
              const SizedBox(
                width: 10.0,
                height: 250.0,
              ),
              Center(
                child: renderImage(
                  facePhiltrmReport.imgUrl,
                  screenW,
                  paddingVal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          ReportParagraph(
            /// Todo delete
            paragraph: faceFeatureReport.description ?? 'NULL',
            fontSize: 15.0,
            defaultFontWeight: FontWeight.w400,
          ),
          const SizedBox(height: 10.0),
          ReportParagraph(
            /// Todo delete
            paragraph: faceTempleReport.description ?? 'NULL',
            fontSize: 15.0,
            defaultFontWeight: FontWeight.w400,
          ),
          const SizedBox(height: 10.0),
          ReportParagraph(
            /// Todo delete
            paragraph: facePhiltrmReport.description ?? 'NULL',
            fontSize: 15.0,
            defaultFontWeight: FontWeight.w400,
          ),
        ],
      ),
    );
  }

  Widget renderImage(String? imgUrl, double screenW, double paddingVal) {
    if (imgUrl == null) {
      return Container(
        width: screenW / 2 - 5 - paddingVal,
        height: 120,
        color: DARK_GREY,
      );
    }
    return Container(
      width: screenW / 2 - 5 - paddingVal,
      height: 120,
      color: Colors.white,
      child: Image.asset(
        'asset/img/report_faceshapedetail_img/$imgUrl',
        fit: BoxFit.fitWidth,
      ),
    );
  }
}

class RenderRecommendedStyleReport extends StatelessWidget {
  final List<SelectedStyleModel> recommendedStylesList;

  const RenderRecommendedStyleReport({
    required this.recommendedStylesList,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (recommendedStylesList.length == 1) {
      return RenderStyleOne(
        hairPickDetails: recommendedStylesList,
        isRecommend: true,
      );
    } else if (recommendedStylesList.length == 2) {
      return RenderStyleTwo(
        hairPickDetails: recommendedStylesList,
        isRecommend: true,
      );
    } else if (recommendedStylesList.length == 3) {
      return RenderStyleThree(hairPickDetails: recommendedStylesList);
    } else {
      /// length==4
      return RenderStyleFour(hairPickDetails: recommendedStylesList);
    }
  }
}

class RenderAvoidStyleReport extends StatelessWidget {
  final List<SelectedStyleModel> avoidStyles;

  const RenderAvoidStyleReport({
    required this.avoidStyles,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (avoidStyles.length == 1) {
      return RenderStyleOne(hairPickDetails: avoidStyles, isRecommend: false);
    } else {
      /// length == 2
      return RenderStyleTwo(hairPickDetails: avoidStyles, isRecommend: false);
    }
  }
}

class ReportButton extends StatelessWidget {
  final bool isMainButton;
  final String title;

  const ReportButton({
    required this.isMainButton,
    required this.title,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;
    return Container(
      width: screenW,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        color: isMainButton ? PRIMARY_BLUE : Colors.white,
        border: isMainButton
            ? null
            : Border.all(
                color: MID_GREY,
                width: 1.0,
              ),
      ),
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 17.0,
            fontWeight: FontWeight.w700,
            color: isMainButton ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}

class RenderDashedLine extends StatelessWidget {
  const RenderDashedLine({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    return SizedBox(
      width: screenW,
      height: 15,
      child: Stack(
        children: [
          Positioned(
            top: 7,
            child: customDashedLinePaint(screenW),
          ),
          Positioned(
            top: 0,
            right: 12,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(pi),
              child: const Icon(
                Icons.cut_outlined,
                size: 15.0,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
