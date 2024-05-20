import 'package:flutter/material.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';

class HbVerticalTwoBtnDialog extends StatelessWidget {
  final String? title;
  final String guide;
  final String topBtnText;
  final void Function() onTopBtnTap;
  final String btmBtnText;
  final void Function() onBtmBtnTap;

  const HbVerticalTwoBtnDialog({
    this.title,
    required this.guide,
    required this.topBtnText,
    required this.onTopBtnTap,
    required this.btmBtnText,
    required this.onBtmBtnTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: HbRound.borderRadiusL),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: IntrinsicHeight(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if(title!=null)
                Padding(
                  padding: const EdgeInsets.only(top: 15.0),
                  child: Flexible(
                    child: Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: HbTypos.dialogTitleTextStyle,
                    ),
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
              Expanded(
                child: HbResponsiveButton(
                  onTap: onTopBtnTap,
                  buttonText: topBtnText,
                  buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
                  btnSize: HbSize.btnS.size,
                  color: HbColor.primaryColor,
                  borderRadius: HbRound.borderRadiusM,
                ),
              ),
              const SizedBox(height: 5.0),
              Expanded(
                child: HbResponsiveButton(
                  onTap: onBtmBtnTap,
                  buttonText: btmBtnText,
                  buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.black),
                  btnSize: HbSize.btnS.size,
                  color: HbColor.lightGrey,
                  borderRadius: HbRound.borderRadiusM,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
