import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/editor/view/editor_init_screen.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

class EditorRouteButton extends StatefulWidget {
  const EditorRouteButton({super.key});

  @override
  State<EditorRouteButton> createState() => _EditorRouteButtonState();
}

class _EditorRouteButtonState extends State<EditorRouteButton> {
  bool _onTap = false;

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.sizeOf(context).width;
    final double buttonW = screenW - HbSize.screenHorizontalPad.size * 2;
    final double buttonH = buttonW * 6 / 7;

    return GestureDetector(
      onTap: () => context.push(EditorInitScreen.routeName),
      onTapDown: (details) {
        setState(() {
          _onTap = true;
        });
      },
      onTapUp: (details) {
        setState(() {
          _onTap = false;
        });
      },
      onTapCancel: () {
        setState(() {
          _onTap = false;
        });
      },
      child: Container(
        width: buttonW,
        height: buttonH,
        decoration: BoxDecoration(
          borderRadius: HbRound.borderRadiusXl,
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: HbRound.borderRadiusXl,
              child: Image.asset('asset/img/home_editor_button1.webp'),
            ),
            Positioned(
                bottom: 0,
                child: ClipRRect(
                    borderRadius: BorderRadius.only(bottomLeft: HbRound.radiusXl, bottomRight: HbRound.radiusXl),
                    child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 1.25,
                          sigmaY: 5,
                        ),
                        child: Container(
                          width: buttonW,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(bottomLeft: HbRound.radiusXl, bottomRight: HbRound.radiusXl),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.25),
                                const Color(0xFF747474).withOpacity(0.25),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child:  Padding(
                            padding: EdgeInsets.only(left: HbSize.screenHorizontalPad.size, right: HbSize.screenHorizontalPad.size, bottom: HbSize.screenHorizontalPad.size, top: 10.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'AI 헤어 에디터',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20.0,
                                  ),
                                ),
                                const SizedBox(height: 3.0),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        '헤어비의 AI 헤어 에디터를 통해,\n나에게 맞는 헤어 스타일을 찾아보세요 ',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.0,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: HbRound.borderRadiusXl,
                                        color: const Color(0xFF747474).withOpacity(0.7),
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
                                        child: Text(
                                          '사용해보기',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13.0,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )))),
            if (_onTap)
              Positioned.fill(
                  child: Container(
                decoration: BoxDecoration(
                  borderRadius: HbRound.borderRadiusXl,
                  color: Colors.black.withOpacity(0.15),
                ),
              )),
          ],
        ),
      ),
    );
  }
}
