import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';

class HbTwoBtnDialog extends StatelessWidget {
  final String title;
  final String guide;
  final String leftBtnText;
  final String rightBtnText;
  final void Function() onLeftBtnTap;
  final void Function() onRightBtnTap;

  const HbTwoBtnDialog({
    required this.title,
    required this.guide,
    required this.leftBtnText,
    required this.rightBtnText,
    required this.onLeftBtnTap,
    required this.onRightBtnTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: HbRound.borderRadiusL,
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: IntrinsicHeight(
            child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.end,
                    //   children: [
                    //     GestureDetector(
                    //         onTap: () {
                    //           context.pop();
                    //         },
                    //         child: const Icon(Icons.close, size: 20.0))
                    //   ],
                    // ),
                    const SizedBox(height: 15.0),
                    Flexible(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: HbTypos.dialogTitleTextStyle,
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    Flexible(
                      child: Text(
                        guide,
                        textAlign: TextAlign.center,
                        style: HbTypos.dialogGuideTextStyle,
                      ),
                    ),
                    const SizedBox(height: 35.0),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Expanded(
                        child: HbResponsiveButton(
                          onTap: onLeftBtnTap,
                          buttonText: leftBtnText,
                          buttonTextStyle: HbTypos.btnTextStyleS,
                          btnSize: HbSize.btnS.size,
                          color: HbColor.lightGrey,
                          borderRadius: HbRound.borderRadiusM,
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: HbResponsiveButton(
                          onTap: onRightBtnTap,
                          buttonText: rightBtnText,
                          buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
                          btnSize: HbSize.btnS.size,
                          color: HbColor.primaryColor,
                          borderRadius: HbRound.borderRadiusM,
                        ),
                      )
                    ])
                  ],
                ))));
  }
}
