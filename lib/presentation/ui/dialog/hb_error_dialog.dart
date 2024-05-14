import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class HbErrorDialog extends StatelessWidget {
  final String errorType;
  final String errorText;

  const HbErrorDialog({
    required this.errorType,
    required this.errorText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.sizeOf(context).width;

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: HbRound.borderRadiusL,
      ),
      child: IntrinsicHeight(
        child: Padding(
          padding: const EdgeInsets.only(top: 20.0, bottom: 10.0, left: 16.0, right: 16.0),
          child: Column(
            children: [
              SizedBox(
                width: (screenW - 80) / 3,
                height: (screenW - 80) / 3,
                child: Image.asset(
                  'asset/img/error_dialog_img.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20.0),
              Flexible(
                child: Text(
                  errorType,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      errorText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              HbResponsiveButton(
                onTap: () {
                  context.pop();
                },
                buttonText: Intl.message('closeButton'),
                buttonTextStyle: const TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
                btnSize: HbSize.btnS.size,
                borderRadius: HbRound.borderRadiusM,
                color: HbColor.primaryColor,
              ),
              // const SizedBox(height: 10.0),
              TextButton(
                onPressed: () async {
                  final Uri url = Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
                  if (await canLaunchUrl(url)) launchUrl(url, mode: LaunchMode.externalApplication);
                },
                child: Text(
                  Intl.message('contactUsButton'),
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
