import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utils/ga_log_event.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hairbe_front/common/const/default_values.dart';

class ErrorScreen extends StatelessWidget {
  static String get routeName => '/error';

  final String? errorText;
  final bool? offPageMove;
  final bool? goHomeScreen;

  const ErrorScreen({
    required this.errorText,
    this.offPageMove,
    this.goHomeScreen,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    GACustomEvents.logScreenView('ErrorScreen');

    return PopScope(
      canPop: offPageMove == true ? false : true,
      child: DefaultLayout(
        child: SafeArea(
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: SizedBox(
              width: screenW > DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      const Text(
                        'ERROR!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        errorText ?? Intl.message('errorMsg'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        child: Image.asset(
                          'asset/img/error_image.png',
                          width: screenW,
                          fit: BoxFit.fitWidth,
                        ),
                      ),
                    ],
                  ),
                  if (offPageMove == null)
                    GestureDetector(
                      onTap: () {
                        context.pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16.0,
                        ),
                        decoration: BoxDecoration(
                          color: PRIMARY_BLUE,
                          borderRadius: BorderRadius.circular(24.0),
                        ),
                        width: screenW / 2,
                        child: Center(
                          child: Text(
                            Intl.message('goBackButton'),
                            style: const TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (goHomeScreen == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: GestureDetector(
                        onTap: () {
                          while (context.canPop()) {
                            context.pop();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16.0,
                          ),
                          decoration: BoxDecoration(
                            color: LIGHT_GREY,
                            borderRadius: BorderRadius.circular(24.0),
                          ),
                          width: screenW / 2,
                          child: Center(
                            child: Text(
                              Intl.message('homeButton'),
                              style: const TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: GestureDetector(
                      onTap: () async {
                        final Uri url = Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
                        if (await canLaunchUrl(url)) launchUrl(url, mode: LaunchMode.externalApplication);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16.0,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24.0),
                          border: Border.all(
                            color: PRIMARY_BLUE,
                            width: 1.0,
                          ),
                        ),
                        width: screenW / 2,
                        child: Center(
                          child: Text(
                            Intl.message('contactUsButton'),
                            style: const TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
