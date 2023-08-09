import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

import '../../common/const/colors.dart';

class EditorSelectScreen extends StatelessWidget {
  const EditorSelectScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultLayout(
      appbar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'AI 헤어 스타일 체험',
          style: TextStyle(
            fontSize: 17.0,
            fontWeight: FontWeight.w400,
            color: Colors.black,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_outlined,
            color: Colors.black,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: ListView(
          children: const [
            SizedBox(height: 10.0),
            EditorAnimationCard(
              beforeImgUrl: 'asset/img/bang_editor1.png',
              afterImgUrl: 'asset/img/bang_editor2.png',
            ),
            SizedBox(height: 12.0),
            EditorCard(),
            SizedBox(height: 12.0),
            EditorCard(),
            SizedBox(height: 36.0),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Coming Soon',
                  style: TextStyle(
                    fontSize: 24.0,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 16.0),
                Text(
                  '기장, 펌, 염색 등 다양한 스타일 체험을\n준비중에 있어요!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.0,
                    color: Color(0xFF6E6E73),
                    fontWeight: FontWeight.w400,
                  ),
                )
              ],
            ),
            SizedBox(height: 36.0),
          ],
        ),
      ),
    );
  }
}

class EditorAnimationCard extends StatefulWidget {
  final String beforeImgUrl;
  final String afterImgUrl;

  const EditorAnimationCard({
    required this.beforeImgUrl,
    required this.afterImgUrl,
    Key? key,
  }) : super(key: key);

  @override
  State<EditorAnimationCard> createState() => _EditorAnimationCardState();
}

class _EditorAnimationCardState extends State<EditorAnimationCard>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(seconds: 2),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.ease,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: 300,
      child: Stack(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22.0),
              child: Image.asset(
                widget.beforeImgUrl,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: FadeTransition(
              opacity: _animation,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22.0),
                child: Image.asset(
                  widget.afterImgUrl,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 16.0,
            right: 16.0,
            left: 16.0,
            child: RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'AI 앞머리 생성하기\n',
                    style: TextStyle(
                      fontFamily: 'Noto Sans',
                      fontWeight: FontWeight.w700,
                      fontSize: 24.0,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text: '\n',
                    style: TextStyle(
                      fontFamily: 'Noto Sans',
                      fontWeight: FontWeight.w400,
                      fontSize: 3.0,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text:
                        '풀뱅? 사이드뱅? 나에게는 어떤 앞머리가 어울릴지 헤어비의 AI 앞머리 스타일링을 통해 확인해보세요!',
                    style: TextStyle(
                      fontFamily: 'Noto Sans',
                      fontSize: 13.0,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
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

class EditorCard extends StatelessWidget {
  const EditorCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 300.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.0),
        color: DARK_GREY,
      ),
    );
  }
}
