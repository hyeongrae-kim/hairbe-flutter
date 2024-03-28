import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:intl/intl.dart';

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
    logScreenView('ErrorScreen');
    final screenW = MediaQuery.of(context).size.width;

    return DefaultLayout(
      appbar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: offPageMove != true
            ? IconButton(
                onPressed: () {
                  context.pop();
                },
                icon: const Icon(
                  Icons.arrow_back_ios_outlined,
                  color: Colors.black,
                ),
              )
            : null,
      ),
      child: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: screenW,
                      child: Text(
                        errorText ?? Intl.message('errorMsg'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Image.asset(
                      'asset/img/error_image.png',
                      width: screenW,
                      fit: BoxFit.fitWidth,
                    ),
                  ],
                ),
              ),
              if (goHomeScreen == true)
                GestureDetector(
                  onTap: () {
                    while(context.canPop()){
                      context.pop();
                    }
                  },
                  child: CustomTextButton(
                    buttonName: Intl.message('homeButton'),
                    buttonColor: PRIMARY_BLUE,
                    fontSize: 17.0,
                    width: screenW,
                    height: 68,
                    fontColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12.0),
            ],
          ),
        ),
      ),
    );
  }
}
