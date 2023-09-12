import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/haireditor/component/scanner_widget.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';

import '../../common/const/colors.dart';
import '../model/hair_editor_request_files_model.dart';

class EditLoadingScreen extends ConsumerWidget {
  const EditLoadingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    HairEditorRequestFilesModel? hairEditorRequestModel = ref.read(hairEditorRequestFilesProvider);
    if (hairEditorRequestModel == null) {
      return const ErrorScreen(
        errorText: '이미지 생성 중 에러가 발생하였습니다.',
      );
    }

    final File bangImg = hairEditorRequestModel.cannyImg;
    final screenW = MediaQuery.of(context).size.width;

    return DefaultLayout(
      backgroundColor: Colors.black,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: screenW, child: LoadingImageWidget(bangImg: bangImg)),
            const SizedBox(height: 24.0),
            const Text(
              '이미지 생성 중이에요',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17.0,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24.0),
            const LoadingProgressBar(),
          ],
        ),
      ),
    );
  }
}

class LoadingImageWidget extends StatefulWidget {
  final File bangImg;

  const LoadingImageWidget({
    required this.bangImg,
    Key? key,
  }) : super(key: key);

  @override
  State<LoadingImageWidget> createState() => _LoadingImageWidgetState();
}

class _LoadingImageWidgetState extends State<LoadingImageWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  // bool scanning = false;

  void animateScanAnimation(bool reverse) {
    if (reverse) {
      _animationController.reverse(from: 1.0);
    } else {
      _animationController.forward(from: 0.0);
    }
  }

  @override
  void initState() {
    _animationController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        animateScanAnimation(true);
      } else if (status == AnimationStatus.dismissed) {
        animateScanAnimation(false);
      }
    });
    _animationController.forward(from: 0.0);
    super.initState();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: Stack(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Image.file(widget.bangImg, fit: BoxFit.fitWidth),
          ),
          ScannerAnimation(false, MediaQuery.of(context).size.width, animation: _animationController),
        ],
      ),
    );
  }
}

class LoadingProgressBar extends StatefulWidget {
  const LoadingProgressBar({Key? key}) : super(key: key);

  @override
  State<LoadingProgressBar> createState() => _LoadingProgressBarState();
}

class _LoadingProgressBarState extends State<LoadingProgressBar> with TickerProviderStateMixin {
  late AnimationController controller;
  double percentage = 0.5;
  int person = 1132;
  int seconds = 115;

  @override
  void initState() {
    controller = AnimationController(
      /// [AnimationController]s can be created with `vsync: this` because of
      /// [TickerProviderStateMixin].
      vsync: this,
      duration: const Duration(seconds: 5),
    )..addListener(() {
        setState(() {});
      });
    controller.repeat(reverse: true);
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              ProgressBar(current: percentage),
              const SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '현재 대기 중: $person',
                    style: const TextStyle(
                      fontSize: 13.0,
                      color: DARK_GREY,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    '${seconds}s 남음',
                    style: const TextStyle(
                      fontSize: 13.0,
                      color: DARK_GREY,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10.0),
        Text(
          '${(percentage * 100).toInt()}%',
          style: const TextStyle(
            fontSize: 15.0,
            color: DARK_GREY,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class ProgressBar extends StatelessWidget {
  final double current;
  final Color color;

  const ProgressBar({
    Key? key,
    required this.current,
    this.color = PRIMARY_BLUE,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const gradient = LinearGradient(
      colors: [
        Color(0xffc449f6),
        Color(0xff5613f5),
        // Color(0xff5956ff),
        // Color(0xff0000ff),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return LayoutBuilder(
      builder: (_, boxConstraints) {
        var x = boxConstraints.maxWidth;
        var percent = (current / 1.0) * x;
        return Stack(
          children: [
            Container(
              width: x,
              height: 13,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1B1C),
                borderRadius: BorderRadius.circular(35),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: percent,
              height: 13,
              decoration: BoxDecoration(
                // color: color,
                gradient: gradient,
                borderRadius: BorderRadius.circular(35),
              ),
            ),
          ],
        );
      },
    );
  }
}
