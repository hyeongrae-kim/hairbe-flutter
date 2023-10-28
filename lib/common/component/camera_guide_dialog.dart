import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:intl/intl.dart';

import '../secure_storage/secure_storage.dart';

class CameraGuideDialog extends StatefulWidget {
  final double height;
  final String language;
  final WidgetRef ref;

  const CameraGuideDialog({
    required this.height,
    required this.ref,
    required this.language,
    Key? key,
  }) : super(key: key);

  @override
  State<CameraGuideDialog> createState() => _CameraGuideDialogState();
}

class _CameraGuideDialogState extends State<CameraGuideDialog> {
  final PageController pageController = PageController(initialPage: 0);

  // Variable to store the current page index
  int currentPage = 0;
  bool isQuitCheck = false;

  @override
  void initState() {
    super.initState();

    pageController.addListener(() {
      setState(() {
        currentPage = pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    FlutterSecureStorage storage = widget.ref.watch(secureStorageProvider);
    final double screenW = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenW - 80 > GUIDE_DIALOG_MAX_WIDTH ? 0 : 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            backgroundColor: LIGHT_GREY,
            insetPadding: EdgeInsets.zero,
            child: Container(
              constraints: const BoxConstraints(
                maxHeight: GUIDE_DIALOG_MAX_HEIGHT,
                maxWidth: GUIDE_DIALOG_MAX_WIDTH,
              ),
              height: widget.height,
              decoration: BoxDecoration(
                color: LIGHT_GREY,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: pageController,
                      children: [
                        CameraGuideFirstPage(language: widget.language),
                        CameraGuideSecondPage(language: widget.language),
                        CameraGuideThirdPage(language: widget.language),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: currentPage == 0 ? PRIMARY_BLUE : DARK_GREY,
                        ),
                        width: 10.0,
                        height: 10.0,
                      ),
                      const SizedBox(width: 10.0),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: currentPage == 1 ? PRIMARY_BLUE : DARK_GREY,
                        ),
                        width: 10.0,
                        height: 10.0,
                      ),
                      const SizedBox(width: 10.0),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: currentPage == 2 ? PRIMARY_BLUE : DARK_GREY,
                        ),
                        width: 10.0,
                        height: 10.0,
                      ),
                    ],
                  ),
                  const SizedBox(height: 15.0),
                  GestureDetector(
                    onTap: () {
                      if (currentPage != 2) {
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease,
                        );
                      } else {
                        if (isQuitCheck) {
                          storage.write(key: "camera_dialog_date", value: DateTime.now().toString());
                        }
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(12.0),
                          bottomRight: Radius.circular(12.0),
                        ),
                        color: PRIMARY_BLUE,
                      ),
                      height: 68.0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentPage != 2 ? Intl.message('nextButton') : Intl.message('confirmButton'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          GestureDetector(
            onTap: () {
              setState(() {
                isQuitCheck = !isQuitCheck;
              });
            },
            child: Container(
              constraints: const BoxConstraints(
                maxWidth: GUIDE_DIALOG_MAX_WIDTH,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    width: 24.0,
                    height: 24.0,
                    decoration: BoxDecoration(
                      color: isQuitCheck ? PRIMARY_BLUE : null,
                      border: isQuitCheck
                          ? null
                          : Border.all(
                              color: DARK_GREY,
                              width: 1.0,
                            ),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 20.0,
                      color: isQuitCheck ? Colors.white : DARK_GREY,
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Text(
                    Intl.message('weekNoShowMsg'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17.0,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Noto Sans',
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CameraGuideFirstPage extends ConsumerWidget {
  // 마스크와 안경을 벗고\n 정면을 바라봐주세요.
  // Take off the mask and glasses\nand look straight ahead.
  final String language;

  const CameraGuideFirstPage({
    required this.language,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Column(
      children: [
        const SizedBox(height: 24.0),
        language == KOREAN ? koDialogMessage() : enDialogMessage(),
        const SizedBox(height: 15.0),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
            ),
            child: Image.asset(
              'asset/img/photo_guide1.png',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }

  Widget enDialogMessage() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 17.0,
          fontWeight: FontWeight.w700,
          fontFamily: 'NotoSans',
          color: Colors.black,
        ),
        children: [
          TextSpan(text: 'Take off the '),
          TextSpan(
            text: 'mask ',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: 'and '),
          TextSpan(
            text: 'glasses\n',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: 'and look straight ahead'),
        ],
      ),
    );
  }

  Widget koDialogMessage() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 21.0,
          fontWeight: FontWeight.w700,
          fontFamily: 'NotoSans',
          color: Colors.black,
        ),
        children: [
          TextSpan(
            text: '마스크',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: '와 '),
          TextSpan(
            text: '안경',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: '을 벗고\n정면을 바라봐주세요.'),
        ],
      ),
    );
  }
}

class CameraGuideSecondPage extends StatelessWidget {
  // 뒷머리는 어깨뒤로\n 넘겨주세요.
  // Pull your hair back\nbehind your shoulders.
  final String language;

  const CameraGuideSecondPage({
    required this.language,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24.0),
        language == KOREAN ? koDialogMessage() : enDialogMessage(),
        const SizedBox(height: 15.0),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
            ),
            child: Image.asset(
              'asset/img/photo_guide2.png',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }

  Widget enDialogMessage() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 17.0,
          fontWeight: FontWeight.w700,
          fontFamily: 'NotoSans',
          color: Colors.black,
        ),
        children: [
          TextSpan(text: 'Pull your hair back\n'),
          TextSpan(
            text: 'behind your shoulders.',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget koDialogMessage() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 21.0,
          fontWeight: FontWeight.w700,
          fontFamily: 'NotoSans',
          color: Colors.black,
        ),
        children: [
          TextSpan(
            text: '뒷머리',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: '는 '),
          TextSpan(
            text: '어깨뒤로\n',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: '넘겨주세요.'),
        ],
      ),
    );
  }
}

class CameraGuideThirdPage extends StatelessWidget {
  // 앞머리는 흰 선 뒤로\n 넘겨주세요.
  // Put your bangs\nabove the white line.
  final String language;

  const CameraGuideThirdPage({
    required this.language,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24.0),
        language == KOREAN ? koDialogMessage() : enDialogMessage(),
        const SizedBox(height: 15.0),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
            ),
            child: Image.asset(
              'asset/img/photo_guide3.png',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }

  Widget enDialogMessage() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 17.0,
          fontWeight: FontWeight.w700,
          fontFamily: 'NotoSans',
          color: Colors.black,
        ),
        children: [
          TextSpan(text: 'Put your '),
          TextSpan(
            text: 'bangs\n',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: 'above the '),
          TextSpan(
            text: 'white line',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget koDialogMessage() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 21.0,
          fontWeight: FontWeight.w700,
          fontFamily: 'NotoSans',
          color: Colors.black,
        ),
        children: [
          TextSpan(
            text: '앞머리',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: '는 '),
          TextSpan(
            text: '흰 선 뒤로\n',
            style: TextStyle(
              color: Colors.red,
            ),
          ),
          TextSpan(text: '넘겨주세요.'),
        ],
      ),
    );
  }
}
