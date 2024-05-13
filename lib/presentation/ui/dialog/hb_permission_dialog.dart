import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:intl/intl.dart';

class HbPermissionDialog extends StatelessWidget {
  final String purpose;
  final void Function() openSettings;

  const HbPermissionDialog({
    required this.purpose,
    required this.openSettings,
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
                    const SizedBox(height: 15.0),
                    Flexible(
                      child: Text(
                        purpose,
                        textAlign: TextAlign.center,
                        style: HbTypos.dialogGuideTextStyle,
                      ),
                    ),
                    const SizedBox(height: 35.0),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Expanded(
                        child: HbResponsiveButton(
                          onTap: (){
                            context.pop();
                          },
                          buttonText: '취소',
                          buttonTextStyle: HbTypos.btnTextStyleS,
                          btnSize: HbSize.btnS.size,
                          color: HbColor.lightGrey,
                          borderRadius: HbRound.borderRadiusM,
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: HbResponsiveButton(
                          onTap: openSettings,
                          buttonText: '설정',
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
