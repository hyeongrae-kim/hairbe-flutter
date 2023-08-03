import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';

class CameraGuideDialog extends StatefulWidget {
  final double height;

  const CameraGuideDialog({
    required this.height,
    Key? key,
  }) : super(key: key);

  @override
  State<CameraGuideDialog> createState() => _CameraGuideDialogState();
}

class _CameraGuideDialogState extends State<CameraGuideDialog> {
  final PageController pageController = PageController(initialPage: 0);

  // Variable to store the current page index
  int currentPage = 0;

  @override
  void initState() {
    // TODO: implement initState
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
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      backgroundColor: LIGHT_GREY,
      child: SizedBox(
        height: widget.height,
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: pageController,
                children: const [
                  CameraGuideFirstPage(),
                  CameraGuideSecondPage(),
                  CameraGuideThirdPage(),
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
                } else{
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
                      currentPage != 2 ? '다음' : '확인',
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
    );
  }
}

class CameraGuideFirstPage extends StatelessWidget {
  const CameraGuideFirstPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24.0),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 21.0,
              fontWeight: FontWeight.w700,
              fontFamily: 'NotoSans',
              color: Colors.black,
            ),
            children: [
              TextSpan(text: '마스크', style: TextStyle(color: Colors.red,),),
              TextSpan(text: '와 '),
              TextSpan(text: '안경',style: TextStyle(color: Colors.red,),),
              TextSpan(text: '을 벗고\n정면을 바라봐주세요.'),
            ],
          ),
        ),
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
}

class CameraGuideSecondPage extends StatelessWidget {
  const CameraGuideSecondPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24.0),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 21.0,
              fontWeight: FontWeight.w700,
              fontFamily: 'NotoSans',
              color: Colors.black,
            ),
            children: [
              TextSpan(text: '뒷머리', style: TextStyle(color: Colors.red,),),
              TextSpan(text: '는 '),
              TextSpan(text: '어깨뒤로\n',style: TextStyle(color: Colors.red,),),
              TextSpan(text: '넘겨주세요.'),
            ],
          ),
        ),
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
}

class CameraGuideThirdPage extends StatelessWidget {
  const CameraGuideThirdPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24.0),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 21.0,
              fontWeight: FontWeight.w700,
              fontFamily: 'NotoSans',
              color: Colors.black,
            ),
            children: [
              TextSpan(text: '앞머리', style: TextStyle(color: Colors.red,),),
              TextSpan(text: '는 '),
              TextSpan(text: '흰 선 뒤로\n',style: TextStyle(color: Colors.red,),),
              TextSpan(text: '넘겨주세요.'),
            ],
          ),
        ),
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
}

