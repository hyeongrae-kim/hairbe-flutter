import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/utils/ga_log_event.dart';
import 'package:hairbe_front/domain/model/faceshape/face_report_data_model.dart';
import 'package:hairbe_front/presentation/faceshape/component/half_background_painter.dart';
import 'package:hairbe_front/presentation/faceshape/component/render_style_name.dart';
import 'package:hairbe_front/presentation/faceshape/view/analysis_report_screen.dart';
import 'package:hairbe_front/presentation/faceshape/view/hairpick_detail_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_init_screen.dart';
import 'package:intl/intl.dart';

class RenderStyleOne extends StatelessWidget {
  final List<SelectedStyleModel> hairPickDetails;
  final bool isRecommend;

  const RenderStyleOne({
    required this.hairPickDetails,
    required this.isRecommend,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    /// 추후 view가 아닌 viewmodel로 옮기야함.
    for (final hairPickDetail in hairPickDetails) {
      if (hairPickDetail.styleName == null || hairPickDetail.hairStyleCode == null) {
        gaEvent("HairPickDetailError", null);
        return Container();
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isRecommend ? recommendedTitle('BEST PICK', PRIMARY_BLUE) : recommendedTitle('WORST PICK', PRIMARY_RED),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              renderHairStyleDescription(
                  screenW, 32.0, '01', hairPickDetails[0].styleName!, hairPickDetails[0].effectedBy!, hairPickDetails[0].hairStyleCode!, context),
              const SizedBox(width: 10),
              renderHairStyleImage(
                hairPickDetails[0].imgUrl,
                screenW,
                32.0,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isRecommend) RenderRecommendStyleButton(recommendedStyles: hairPickDetails),
          if (!isRecommend) RenderAvoidStyleButtons(avoidStyles: hairPickDetails),
        ],
      ),
    );
  }
}

class RenderStyleTwo extends StatelessWidget {
  final List<SelectedStyleModel> hairPickDetails;
  final bool isRecommend;

  const RenderStyleTwo({
    required this.hairPickDetails,
    required this.isRecommend,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    /// Todo: 추후 view가 아닌 viewmodel로 옮기야함.
    for (final hairPickDetail in hairPickDetails) {
      if (hairPickDetail.styleName == null || hairPickDetail.hairStyleCode == null) {
        gaEvent("HairPickDetailError", null);
        return Container();
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isRecommend ? recommendedTitle('BEST PICK', PRIMARY_BLUE) : recommendedTitle('WORST PICK', PRIMARY_RED),
          const SizedBox(height: 24.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  renderHairStyleDescription(
                    screenW,
                    32.0,
                    '01',
                    hairPickDetails[0].styleName!,
                    hairPickDetails[0].effectedBy!,
                    hairPickDetails[0].hairStyleCode!,
                    context,
                  ),
                ],
              ),
              const SizedBox(width: 10.0),
              Column(
                children: [
                  renderHairStyleDescription(
                    screenW,
                    32.0,
                    '02',
                    hairPickDetails[1].styleName!,
                    hairPickDetails[1].effectedBy!,
                    hairPickDetails[1].hairStyleCode!,
                    context,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15.0),
          Row(
            children: [
              Column(
                children: [
                  renderHairStyleImage(
                    hairPickDetails[0].imgUrl,
                    screenW,
                    32.0,
                  ),
                ],
              ),
              const SizedBox(width: 10.0),
              Column(
                children: [
                  renderHairStyleImage(
                    hairPickDetails[1].imgUrl,
                    screenW,
                    32.0,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isRecommend) RenderRecommendStyleButton(recommendedStyles: hairPickDetails),
          if (!isRecommend) RenderAvoidStyleButtons(avoidStyles: hairPickDetails),
        ],
      ),
    );
  }
}

class RenderStyleThree extends StatelessWidget {
  final List<SelectedStyleModel> hairPickDetails;

  const RenderStyleThree({
    required this.hairPickDetails,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    /// Todo: 추후 view가 아닌 viewmodel로 옮기야함.
    for (final hairPickDetail in hairPickDetails) {
      if (hairPickDetail.styleName == null || hairPickDetail.hairStyleCode == null) {
        gaEvent("HairPickDetailError", null);
        return Container();
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          recommendedTitle('BEST PICK', PRIMARY_BLUE),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              renderHairStyleDescription(
                screenW,
                32.0,
                '01',
                hairPickDetails[0].styleName!,
                hairPickDetails[0].effectedBy!,
                hairPickDetails[0].hairStyleCode!,
                context,
              ),
              const SizedBox(width: 10),
              renderHairStyleImage(
                hairPickDetails[0].imgUrl,
                screenW,
                32.0,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              renderHairStyleImage(
                hairPickDetails[1].imgUrl,
                screenW,
                32.0,
              ),
              const SizedBox(width: 10),
              renderHairStyleDescription(
                screenW,
                32.0,
                '02',
                hairPickDetails[1].styleName!,
                hairPickDetails[1].effectedBy!,
                hairPickDetails[1].hairStyleCode!,
                context,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              renderHairStyleDescription(
                screenW,
                32.0,
                '03',
                hairPickDetails[2].styleName!,
                hairPickDetails[2].effectedBy!,
                hairPickDetails[2].hairStyleCode!,
                context,
              ),
              const SizedBox(width: 10),
              renderHairStyleImage(
                hairPickDetails[2].imgUrl,
                screenW,
                32.0,
              ),
            ],
          ),
          const SizedBox(height: 24),
          RenderRecommendStyleButton(recommendedStyles: hairPickDetails),
        ],
      ),
    );
  }
}

class RenderStyleFour extends StatelessWidget {
  final List<SelectedStyleModel> hairPickDetails;

  const RenderStyleFour({
    required this.hairPickDetails,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    /// Todo: 추후 view가 아닌 viewmodel로 옮기야함.
    for (final hairPickDetail in hairPickDetails) {
      if (hairPickDetail.styleName == null || hairPickDetail.hairStyleCode == null) {
        gaEvent("HairPickDetailError", null);
        return Container();
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          recommendedTitle('BEST PICK', PRIMARY_BLUE),
          const SizedBox(height: 24.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  renderHairStyleDescription(
                    screenW,
                    32.0,
                    '01',
                    hairPickDetails[0].styleName!,
                    hairPickDetails[0].effectedBy!,
                    hairPickDetails[0].hairStyleCode!,
                    context,
                  ),
                ],
              ),
              const SizedBox(width: 10.0),
              Column(
                children: [
                  renderHairStyleDescription(
                    screenW,
                    32.0,
                    '02',
                    hairPickDetails[1].styleName!,
                    hairPickDetails[1].effectedBy!,
                    hairPickDetails[1].hairStyleCode!,
                    context,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15.0),
          Row(
            children: [
              Column(
                children: [
                  renderHairStyleImage(
                    hairPickDetails[0].imgUrl,
                    screenW,
                    32.0,
                  ),
                ],
              ),
              const SizedBox(width: 10.0),
              Column(
                children: [
                  renderHairStyleImage(
                    hairPickDetails[1].imgUrl,
                    screenW,
                    32.0,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  renderHairStyleDescription(
                    screenW,
                    32.0,
                    '03',
                    hairPickDetails[2].styleName!,
                    hairPickDetails[2].effectedBy!,
                    hairPickDetails[2].hairStyleCode!,
                    context,
                  ),
                ],
              ),
              const SizedBox(width: 10.0),
              Column(
                children: [
                  renderHairStyleDescription(
                    screenW,
                    32.0,
                    '04',
                    hairPickDetails[3].styleName!,
                    hairPickDetails[3].effectedBy!,
                    hairPickDetails[3].hairStyleCode!,
                    context,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15.0),
          Row(
            children: [
              Column(
                children: [
                  renderHairStyleImage(
                    hairPickDetails[2].imgUrl,
                    screenW,
                    32.0,
                  ),
                ],
              ),
              const SizedBox(width: 10.0),
              Column(
                children: [
                  renderHairStyleImage(
                    hairPickDetails[3].imgUrl,
                    screenW,
                    32.0,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          RenderRecommendStyleButton(recommendedStyles: hairPickDetails),
        ],
      ),
    );
  }
}

class RenderRecommendStyleButton extends StatelessWidget {
  final List<SelectedStyleModel> recommendedStyles;

  const RenderRecommendStyleButton({
    required this.recommendedStyles,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            logButtonClick('HairStyleRecommendButton');

            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return HairPickDetailScreen(
                    hairPickDetails: recommendedStyles,
                    isRecommend: true,
                  );
                },
              ),
            );
          },
          child: ReportButton(
            isMainButton: true,
            title: Intl.message('reportRecommendReasonButton'),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class RenderAvoidStyleButtons extends StatelessWidget {
  final List<SelectedStyleModel> avoidStyles;

  const RenderAvoidStyleButtons({
    required this.avoidStyles,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            logButtonClick('HairStyleAvoidButton');

            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return HairPickDetailScreen(
                    hairPickDetails: avoidStyles,
                    isRecommend: false,
                  );
                },
              ),
            );
          },
          child: ReportButton(
            isMainButton: true,
            title: Intl.message('reportAvoidReasonButton'),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            logButtonClick('CheckHairOverlayImageButton');
            context.push(EditorInitScreen.routeName);
          },
          child: ReportButton(
            isMainButton: false,
            title: Intl.message('reportGoEditorButton'),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

Widget renderHairStyleDescription(
    double screenW, double paddingVal, String num, String style, String description, String styleCode, BuildContext context) {
  return SizedBox(
    width: screenW / 2 - paddingVal - 5,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              num,
              style: const TextStyle(
                color: PRIMARY_BLUE,
                fontWeight: FontWeight.w700,
                fontSize: 17.0,
              ),
            ),
            const SizedBox(width: 5.0),
            CustomPaint(
              painter: HalfBackgroundPainter(
                text: renderStyleName(styleCode),
                context: context,
                textStyle: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 13.0,
                ),
              ),
              child: Text(
                renderStyleName(styleCode),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 13.0,
                ),
              ),
            ),
          ],
        ),
        Text(
          style,
          style: const TextStyle(
            fontSize: 17.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10.0),
        Text(
          description,
          style: const TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}

Widget renderHairStyleImage(String? src, double screenW, double paddingVal) {
  if (src == null) {
    return Container(
      width: screenW / 2 - paddingVal - 5,
      height: 210,
      color: DARK_GREY,
    );
  }

  return Container(
    width: screenW / 2 - paddingVal - 5,
    height: 210,
    color: Colors.white,
    child: Image.network(
      src,
      fit: BoxFit.fitHeight,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: screenW / 2 - paddingVal - 5,
          height: 210,
          color: DARK_GREY,
        );
      },
    ),
  );
}

Widget recommendedTitle(String str, Color color) {
  return RichText(
    text: TextSpan(
      children: [
        TextSpan(
          text: Intl.message('reportTitlePrefix'),
          style: const TextStyle(
            letterSpacing: -0.7,
            fontSize: 24.0,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        TextSpan(
          text: str,
          style: TextStyle(
            letterSpacing: -0.7,
            fontSize: 24.0,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            backgroundColor: color,
          ),
        ),
      ],
    ),
  );
}
