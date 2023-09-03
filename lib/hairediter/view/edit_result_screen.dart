import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/hairediter/component/circle_button.dart';

import '../../common/const/colors.dart';

class EditResultScreen extends StatefulWidget {
  const EditResultScreen({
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
      backgroundColor: Colors.white,
      appbar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_outlined,
            color: Colors.black,
            size: 24.0,
          ),
        ),
      ),
      child: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            Stack(
              children: [
                Container(width: screenW, height: screenW, color: Colors.grey),
                Positioned(
                  top: 24.0,
                  left: screenW / 2 - 64,
                  child: AnimatedOpacity(
                    opacity: showDialog ? 1.0 : 0.0,
                    duration: const Duration(
                      milliseconds: 600,
                    ),
                    curve: showDialog ? Curves.easeIn : Curves.easeOut,
                    child: saveDialog(),
                  ),
                ),
              ],
            ),
            const _Buttons(),
          ],
        ),
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: (){},
            child: const CircleButton(
              buttonSize: 95.0,
              buttonColor: LIGHT_GREY,
              iconSize: 40.0,
              iconColor: Colors.black,
              icon: Icons.link_rounded,
              buttonName: '공유',
              buttonNameColor: Colors.black,
            ),
          ),
          GestureDetector(
            onTap: (){},
            child: const CircleButton(
              buttonSize: 95.0,
              buttonColor: PRIMARY_BLUE,
              iconSize: 40.0,
              iconColor: Colors.white,
              icon: Icons.save_alt_rounded,
              buttonName: '저장',
              buttonNameColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class ShowResult extends ConsumerStatefulWidget {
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
  ConsumerState<ShowResult> createState() => _ShowResultState();
}

class _ShowResultState extends ConsumerState<ShowResult> with TickerProviderStateMixin {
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
