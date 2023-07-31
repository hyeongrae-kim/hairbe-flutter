import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/component/report_paragraph.dart';
import 'package:hairbe_front/faceshape/utills/half_background_painter.dart';
import 'package:hairbe_front/hair/provider/hairbook_provider.dart';
import 'package:hairbe_front/hair/view/hairbook_screen.dart';

import '../../common/const/colors.dart';
import '../../hair/model/hairbook_params_model.dart';
import '../model/face_report_data_model.dart';

const List<String> subTitles = ['기장', '앞머리', '레이어드, 펌'];

class HairPickDetailScreen extends StatelessWidget {
  final List<SelectedStyleModel> hairPickDetails;
  final bool isRecommend;

  const HairPickDetailScreen({
    required this.hairPickDetails,
    required this.isRecommend,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool hasError = checkError();
    if (hasError) {
      return const ErrorScreen(errorText: '잘못된 접근입니다.');
    }

    if(isRecommend){
      logScreenView("HairStyleRecommendScreen");
    } else{
      logScreenView("HairStyleAvoidScreen");
    }

    return DefaultLayout(
      child: SafeArea(
        bottom: false,
        top: true,
        child: ListView(
          padding: EdgeInsets.zero,
          children: hairPickDetails.asMap().entries.map((e) {
            int num = e.key + 1;
            SelectedStyleModel hairPickDetail = e.value;
            return Column(
              children: [
                SelectedStyleReason(
                  selectedStyle: hairPickDetail,
                  num: num,
                  isRecommend: isRecommend,
                ),
                if (hairPickDetail.selectedReason.imgUrls != null && hairPickDetail.selectedReason.imgUrls!.isNotEmpty)
                  ImagesList(
                    imgUrls: hairPickDetail.selectedReason.imgUrls,
                    hairStyle: hairPickDetail.styleName,
                    hairStyleCode: hairPickDetail.hairStyleCode,
                  ),
                const SizedBox(height: 24.0),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  bool checkError() {
    for (final hairPickDetail in hairPickDetails) {
      if (hairPickDetail.styleName == null || (hairPickDetail.styleName != null && hairPickDetail.styleName!.isEmpty)) {
        gaEvent("HairPickDetailError", null);
        return true;
      }
      if (hairPickDetail.hairStyleCode == null) {
        gaEvent("HairPickDetailError", null);
        return true;
      }

      final reason = hairPickDetail.selectedReason;
      if (reason.writtenAbout == null) {
        gaEvent("HairPickDetailSelectedReasonElementError", null);
        return true;
      }
      if (reason.reason.title == null || reason.reason.paragraphs == null || reason.reason.summerys == null) {
        gaEvent("SelectedStyleDetailReasonError", null);
        return true;
      }
    }
    return false;
  }
}

class SelectedStyleReason extends StatelessWidget {
  final SelectedStyleModel selectedStyle;
  final int num;
  final bool isRecommend;

  const SelectedStyleReason({
    required this.selectedStyle,
    required this.num,
    required this.isRecommend,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    return Column(
      children: [
        renderMainImage(
          screenW,
          selectedStyle.imgUrl,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            children: [
              const SizedBox(height: 24.0),

              /// Title for selected reason. (styleName)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    num.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      backgroundColor: Colors.black,
                      fontSize: 24.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 5.0),
                  Flexible(
                    child: Text(
                      selectedStyle.styleName!,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 24.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),

              /// SubTitle 밑줄이 들어간 스타일에 대한 부가적인 설명
              Text(
                selectedStyle.selectedReason.writtenAbout!,
                style: const TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w400,
                  decoration: TextDecoration.underline,
                ),
              ),

              /// 헤어 스타일 추천/비추천에 대한 detail descriptions
              SelectedStyleDetailReason(
                selectedStyleReason: selectedStyle.selectedReason.reason,
              ),
              if (selectedStyle.selectedReason.preferredStyling != null)
                SelectedStyleDetailReason(
                  selectedStyleReason: selectedStyle.selectedReason.preferredStyling!,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget renderMainImage(double screenW, String? imgUrl) {
    if (imgUrl == null) {
      return Container(
        width: screenW,
        height: 250,
        color: DARK_GREY,
      );
    }
    return Container(
      width: screenW,
      height: 250,
      color: Colors.white,
      child: Image.network(
        imgUrl,
        fit: BoxFit.fitWidth,
        errorBuilder: (BuildContext context, Object? object, StackTrace? stackTrace){
          return Container(
            width: screenW,
            height: 250,
            color: DARK_GREY,
          );
        },
      ),
    );
  }
}

class SelectedStyleDetailReason extends StatelessWidget {
  final SelectedStyleDetailReasonModel selectedStyleReason;

  const SelectedStyleDetailReason({
    required this.selectedStyleReason,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24.0),

        /// Reason title
        if (selectedStyleReason.summerys!.isNotEmpty && selectedStyleReason.paragraphs!.isNotEmpty)
          Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 3.0,
                    height: 27.0,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 5.0),
                  Flexible(
                    child: CustomPaint(
                      painter: HalfBackgroundPainter(
                        text: selectedStyleReason.title!,
                        context: context,
                        textStyle: const TextStyle(
                          fontSize: 17.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(
                        selectedStyleReason.title!,
                        style: const TextStyle(
                          fontSize: 17.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
            ],
          ),

        /// Reason Summerys
        ...selectedStyleReason.summerys!.map((s) {
          return renderSummery(s);
        }).toList(),
        const SizedBox(height: 14.0),

        /// Reason Paragraph
        ...selectedStyleReason.paragraphs!.map((p) {
          if (p != null && p.isNotEmpty) {
            return Column(
              children: [
                const SizedBox(height: 10.0),
                ReportParagraph(
                  paragraph: p,
                  fontSize: 15.0,
                  defaultFontWeight: FontWeight.w400,
                ),
              ],
            );
          } else {
            return Container();
          }
        }).toList(),
      ],
    );
  }

  Widget renderSummery(String? summery) {
    if (summery == null || summery.isEmpty) {
      return Container();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 5,
          height: 5,
          margin: const EdgeInsets.only(
            top: 8.0,
          ),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 5.0),
        Flexible(
          child: Text(
            summery,
            style: const TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class ImagesList extends ConsumerWidget {
  final List<String?>? imgUrls;
  final String? hairStyle;
  final String? hairStyleCode;

  const ImagesList({
    required this.imgUrls,
    required this.hairStyle,
    required this.hairStyleCode,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool hasImage = true;
    if (imgUrls != null && imgUrls!.isEmpty) {
      hasImage = false;
    }

    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.only(left: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24.0),
          SizedBox(
            width: screenW,
            height: 170,
            child: ListView.separated(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: imgUrls!.length > 4 ? 4 : imgUrls!.length,
              itemBuilder: (BuildContext context, int index) {
                if (imgUrls![index] == null) {
                  return Container(
                    width: screenW,
                    height: 170,
                    color: DARK_GREY,
                  );
                }
                return Container(
                  width: 110,
                  height: 170,
                  color: Colors.white,
                  child: Image.network(
                    imgUrls![index]!,
                    fit: BoxFit.fitHeight,
                    errorBuilder: (BuildContext context, Object? object, StackTrace? stackTrace){
                      return Container(
                        width: 110,
                        height: 170,
                        color: DARK_GREY,
                      );
                    },
                  ),
                );
              },
              separatorBuilder: (BuildContext context, int index) => Container(width: 16.0),
            ),
          ),
          const SizedBox(height: 10.0),
          if (hasImage)
            GestureDetector(
              onTap: () {
                HairBookParamsModel hairBookParams = const HairBookParamsModel(
                  hairLength: null,
                  perm: null,
                  layered: null,
                  bang: null,
                );
                if (hairStyleCode!.contains("LENGTH")) {
                  hairBookParams = hairBookParams.copyWith(hairLength: hairStyleCode);
                } else if (hairStyleCode!.contains("PERM")) {
                  hairBookParams = hairBookParams.copyWith(perm: hairStyleCode);
                } else if (hairStyleCode!.contains("LAYERED")) {
                  hairBookParams = hairBookParams.copyWith(layered: hairStyleCode);
                } else if (hairStyleCode!.contains("BANG")) {
                  hairBookParams = hairBookParams.copyWith(bang: hairStyleCode);
                }
                /// Todo delete
                gaEvent('MoreHairImageButton', null);

                logButtonClick('MoreHairImageButton');
                ref.read(hairBookParamsProvider.notifier).update((state) => hairBookParams);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return const HairBookScreen();
                    },
                  ),
                );
              },
              child: Text(
                '#$hairStyle 더 보러가기 >',
                style: const TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w400,
                  color: PRIMARY_BLUE,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
