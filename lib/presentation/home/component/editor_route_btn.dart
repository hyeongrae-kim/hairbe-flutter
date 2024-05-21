import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/editor/view/editor_init_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

class EditorRouteButton extends StatefulWidget {
  final double buttonW;
  final double buttonH;

  const EditorRouteButton({
    required this.buttonW,
    required this.buttonH,
    super.key,
  });

  @override
  State<EditorRouteButton> createState() => _EditorRouteButtonState();
}

class _EditorRouteButtonState extends State<EditorRouteButton> with TickerProviderStateMixin {
  final int animatedTime = 1300;
  final int animationWaitTime = 3200;
  final int animationPauseTime = 300;

  late double sliderPosition;
  final double _sliderButtonSize = 25.0;
  final double _sliderButtonGestureSize = 40.0;

  late AnimationController _beforeController;
  late Animation _beforeAnimation;
  late AnimationController _afterController;
  late Animation _afterAnimation;

  final List<String> beforeLeftImagePaths = ['asset/img/home_editor_button1.webp', 'asset/img/home_report_button1.webp'];
  final List<String> beforeRightImagePaths = ['asset/img/home_report_button1.webp', 'asset/img/home_editor_button1.webp'];
  final List<String> afterLeftImagePaths = ['asset/img/home_report_button1.webp', 'asset/img/home_editor_button1.webp'];
  final List<String> afterRightImagePaths = ['asset/img/home_editor_button1.webp', 'asset/img/home_report_button1.webp'];

  bool pause = false;
  int _beforeImgIndex = 0;
  int _afterImgIndex = 0;

  @override
  void initState() {
    sliderPosition = widget.buttonW / 2;
    super.initState();

    _beforeController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: animatedTime),
    )..addStatusListener(beforeAnimationStatusListener);

    _afterController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: animatedTime),
    )..addStatusListener(afterAnimationStatusListener);

    _beforeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_beforeController);
    _afterAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_afterController);

    startAnimations();
  }

  @override
  void dispose() {
    _beforeController.dispose();
    _afterController.dispose();
    super.dispose();
  }

  void afterAnimationStatusListener(AnimationStatus status) async {
    if (!pause) {
      if (status == AnimationStatus.completed) {
        await Future.delayed(Duration(milliseconds: animationWaitTime)).whenComplete(() {
          if (!pause) _afterController.reverse(from: 1.0);
        });
      } else if (status == AnimationStatus.dismissed) {
        setState(() {
          _afterImgIndex = (_afterImgIndex + 1) % afterLeftImagePaths.length;
        });
        await Future.delayed(Duration(milliseconds: animationWaitTime)).whenComplete(() {
          if (!pause) _afterController.forward(from: 0);
        });
      }
    }
  }

  void beforeAnimationStatusListener(AnimationStatus status) async {
    if (!pause) {
      if (status == AnimationStatus.completed) {
        await Future.delayed(Duration(milliseconds: animationWaitTime)).whenComplete(() {
          if (!pause) _beforeController.reverse(from: 1.0);
        });
      } else if (status == AnimationStatus.dismissed) {
        setState(() {
          _beforeImgIndex = (_beforeImgIndex + 1) % beforeLeftImagePaths.length;
        });
        await Future.delayed(Duration(milliseconds: animationWaitTime)).whenComplete(() {
          if (!pause) _beforeController.forward(from: 0);
        });
      }
    }
  }

  void startAnimations() {
    if (!pause) _beforeController.forward(from: 0);
    Future.delayed(Duration(milliseconds: animatedTime + animationWaitTime)).whenComplete(() {
      if (!pause) _afterController.forward(from: 0);
    });
  }

  void stopAnimations() {
    _afterController.stop();
    _beforeController.stop();
    setState(() {
      pause = true;
    });
    if (_afterController.value > _beforeController.value) {
      _afterController.animateTo(1, duration: Duration(milliseconds: animationPauseTime));
      _beforeController.animateTo(0, duration: Duration(milliseconds: animationPauseTime));
    } else {
      _afterController.animateTo(0, duration: Duration(milliseconds: animationPauseTime));
      _beforeController.animateTo(1, duration: Duration(milliseconds: animationPauseTime));
    }
  }

  void resumeAnimations() {
    if (_afterController.value == 1) {
      _afterController.reverse(from: 1);
      _beforeController.forward(from: 0);
    } else {
      _afterController.forward(from: 0);
      _beforeController.reverse(from: 1);
    }
    setState(() {
      pause = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push(EditorInitScreen.routeName);
      },
      child: Container(
        width: widget.buttonW,
        height: widget.buttonH,
        decoration: BoxDecoration(
          borderRadius: HbRound.borderRadiusXl,
          gradient: const LinearGradient(
            colors: [Color(0xFFB6C4C9), Color(0xFFBECCCE)],
          ),
          boxShadow: [
            BoxShadow(
              color: HbColor.deepDarkGrey.withOpacity(0.5),
              blurRadius: 6.0,
              spreadRadius: 0.0,
              offset: const Offset(1.5, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipPath(
                clipper: LeftImageClipper(sliderPosition, HbRound.xl),
                child: Center(
                  child: Image.asset(
                    opacity: _beforeController,
                    beforeLeftImagePaths[_beforeImgIndex],
                    height: widget.buttonH * 0.9,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipPath(
                clipper: LeftImageClipper(sliderPosition, HbRound.xl),
                child: Center(
                  child: Image.asset(
                    opacity: _afterController,
                    afterLeftImagePaths[_afterImgIndex],
                    height: widget.buttonH * 0.9,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipPath(
                clipper: RightImageClipper(sliderPosition, HbRound.xl),
                child: Center(
                  child: Image.asset(
                    opacity: _beforeController,
                    beforeRightImagePaths[_beforeImgIndex],
                    height: widget.buttonH * 0.9,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipPath(
                clipper: RightImageClipper(sliderPosition, HbRound.xl),
                child: Center(
                  child: Image.asset(
                    opacity: _afterController,
                    afterRightImagePaths[_afterImgIndex],
                    height: widget.buttonH * 0.9,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
            ),
            Positioned(
              left: sliderPosition,
              child: Container(
                width: 2.0, // Bar width
                height: widget.buttonH,
                color: const Color(0xFFF3F3F3),
              ),
            ),
            Positioned(
              left: sliderPosition - (_sliderButtonSize) / 2,
              top: widget.buttonH / 2 + (_sliderButtonSize),
              child: GestureDetector(
                onTapDown: (details) {
                  stopAnimations();
                },
                onPanUpdate: (details) {
                  RenderBox box = context.findRenderObject() as RenderBox;
                  Offset localPosition = box.globalToLocal(details.globalPosition);
                  if(localPosition.dx < _sliderButtonSize/2+10 || localPosition.dx > widget.buttonW-_sliderButtonSize/2-10) return;
                  setState(() {
                    sliderPosition = localPosition.dx;
                  });
                },
                onPanEnd: (details) => resumeAnimations(),
                onTapUp: (details) => resumeAnimations(),
                child: Container(
                  width: _sliderButtonSize,
                  height: _sliderButtonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF3F3F3),
                    boxShadow: [
                      BoxShadow(
                        color: HbColor.deepDarkGrey.withOpacity(0.5),
                        blurRadius: 6.0,
                        spreadRadius: 0.0,
                        offset: const Offset(1.5, 5),
                      ),
                    ],
                  ),
                  child: Center(child: Icon(Icons.swap_horiz_rounded, size: 15.0, color: HbColor.deepDarkGrey)),
                ),
              ),
            ),
            Positioned(bottom: 0, child: buttonTitle()),
          ],
        ),
      ),
    );
  }

  Widget buttonTitle() {
    return Container(
      width: widget.buttonW,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(bottomLeft: HbRound.radiusXl, bottomRight: HbRound.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            HbColor.deepDarkGrey.withOpacity(0.3),
            Colors.transparent,
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
            left: HbSize.screenHorizontalPad.size, right: HbSize.screenHorizontalPad.size, bottom: HbSize.screenHorizontalPad.size, top: 10.0),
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
                    '헤어비의 AI 헤어 에디터를 통해,\n나에게 맞는 스타일을 찾아보세요.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.0,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Container(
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class RightImageClipper extends CustomClipper<Path> {
  final double xOffset;
  final double borderRadius;

  RightImageClipper(this.xOffset, this.borderRadius);

  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(size.width, 0);
    path.lineTo(xOffset, 0);
    path.lineTo(xOffset, size.height);
    path.lineTo(size.width, size.height);

    if (xOffset < borderRadius) {
      final double yOffset = borderRadius - xOffset;
      path.addArc(Rect.fromCircle(center: Offset(borderRadius, borderRadius), radius: borderRadius), 3.14, 1.57);
      path.addArc(Rect.fromCircle(center: Offset(borderRadius, size.height - borderRadius), radius: borderRadius), 1.57, 1.57);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return true;
  }
}

class LeftImageClipper extends CustomClipper<Path> {
  final double xOffset;
  final double borderRadius;

  LeftImageClipper(this.xOffset, this.borderRadius);

  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 0);
    path.lineTo(xOffset, 0);
    path.lineTo(xOffset, size.height);
    path.lineTo(0, size.height);

    if (xOffset < borderRadius) {
      final double yOffset = borderRadius - xOffset;
      path.addArc(Rect.fromCircle(center: Offset(borderRadius, borderRadius), radius: borderRadius), 3.14, 1.57);
      path.addArc(Rect.fromCircle(center: Offset(borderRadius, size.height - borderRadius), radius: borderRadius), 1.57, 1.57);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return true;
  }
}
