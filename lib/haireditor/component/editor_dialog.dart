import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/view/album_screen.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditorGuideDialog extends StatefulWidget {
  final double height;
  final String language;

  const EditorGuideDialog({
    required this.height,
    required this.language,
    Key? key,
  }) : super(key: key);

  @override
  State<EditorGuideDialog> createState() => _EditorGuideDialogState();
}

class _EditorGuideDialogState extends State<EditorGuideDialog> {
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
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                    onTap: () async {
                      if (currentPage != 2) {
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease,
                        );
                      } else {
                        if (isQuitCheck) {
                          SharedPreferences? pref = await SharedPreferences.getInstance();
                          pref.setString(MEN_EDITOR_DIALOG_DATE_KEY, DateTime.now().toString());
                        }
                        if (context.mounted) {
                          context.pop();
                          context.push(AlbumScreen.routeName);
                        }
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
        Text(
          Intl.message('editorDialogFirst'),
          textAlign: TextAlign.center,
          style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: language == KOREAN ? 17.0 : 17.0,
              color: Colors.black
          ),
        ),
        const SizedBox(height: 15.0),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
            ),
            child: Image.asset(
              'asset/img/editor_dialog1.png',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }
}

class CameraGuideSecondPage extends ConsumerWidget {
  final String language;

  const CameraGuideSecondPage({
    required this.language,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 24.0),
        Text(
          Intl.message('editorDialogSecond'),
          textAlign: TextAlign.center,
          style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: language == KOREAN ? 17.0 : 17.0,
              color: Colors.black
          ),
        ),
        const SizedBox(height: 15.0),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
            ),
            child: Image.asset(
              'asset/img/editor_dialog2.png',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }
}

class CameraGuideThirdPage extends ConsumerWidget {
  final String language;

  const CameraGuideThirdPage({
    required this.language,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 24.0),
        Text(
          Intl.message('editorDialogThird'),
          textAlign: TextAlign.center,
          style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: language == KOREAN ? 17.0 : 17.0,
              color: Colors.black
          ),
        ),
        const SizedBox(height: 15.0),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
            ),
            child: Image.asset(
              'asset/img/editor_dialog3.png',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }
}