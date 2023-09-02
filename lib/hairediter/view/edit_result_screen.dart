import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

import '../../common/const/colors.dart';

class EditResultScreen extends StatefulWidget {
  final Uint8List resultImgFile;

  const EditResultScreen({
    required this.resultImgFile,
    Key? key,
  }) : super(key: key);

  @override
  State<EditResultScreen> createState() => _EditResultScreenState();
}

class _EditResultScreenState extends State<EditResultScreen> {
  bool showDialog = false;

  // void _showSaveDialog() {
  //   setState(() {
  //     _showDialog = true;
  //   });
  //
  //   // Wait for a certain duration before hiding the dialog
  //   Future.delayed(const Duration(seconds: 2), () {
  //     setState(() {
  //       _showDialog = false;
  //     });
  //   });
  // }

  Widget saveDialog() {
    return Container(
      width: 128.0,
      height: 40.0,
      decoration: BoxDecoration(
        color: PRIMARY_BLUE.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.white,
            size: 17.0,
          ),
          SizedBox(width: 10.0),
          Text(
            '저장완료!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.0,
              fontWeight: FontWeight.w400,
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    return DefaultLayout(
      backgroundColor: Colors.yellow,
      appbar: AppBar(),
      child: Stack(
        children: [
          SafeArea(
            top: true,
            child: Column(
              children: [
                const SizedBox(height: 10.0),
                Image.memory(
                  widget.resultImgFile,
                ),
              ],
            ),
          ),
          Positioned(
            top: 24.0,
            left: screenW / 2 - 64,
            child: AnimatedOpacity(
              opacity: showDialog ? 1.0 : 0.0,
              duration: Duration(
                milliseconds: 600,
              ),
              curve: showDialog ? Curves.easeIn : Curves.easeOut,
              child: saveDialog(),
            ),
          ),
        ],
      ),
    );
  }
}

class ShowResult extends StatefulWidget {
  final Uint8List userInteractionImage;
  final double width;
  final double height;

  const ShowResult({
    required this.userInteractionImage,
    required this.width,
    required this.height,
    Key? key,
  }) : super(key: key);

  @override
  State<ShowResult> createState() => _ShowResultState();
}

class _ShowResultState extends State<ShowResult> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(seconds: 2),
    vsync: this,
  )..forward();

  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeIn,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          width: widget.width,
          height: widget.height,
          child: Image.memory(
            widget.userInteractionImage,
            fit: BoxFit.fitWidth,
          ),
        ),
        SizedBox(
          width: widget.width,
          height: widget.height,
          child: FadeTransition(
            opacity: _animation,
            child: Image.asset(
              'asset/img/bang_result_sample1.png',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }
}