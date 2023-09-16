import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/haireditor/component/circle_button.dart';
import 'package:hairbe_front/haireditor/utills/editor_prefs_clear.dart';
import 'package:hairbe_front/haireditor/view/editor_select_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/const/ai_img_values.dart';
import '../../common/const/colors.dart';
import '../provider/hair_editor_result_path_provider.dart';

class EditResultScreen extends ConsumerWidget {
  final File beforeImg;

  const EditResultScreen({
    required this.beforeImg,
    Key? key,
  }) : super(key: key);

  final bool showDialog = false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenW = MediaQuery.of(context).size.width;

    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: DefaultLayout(
        backgroundColor: Colors.white,
        appbar: _appbar(context),
        child: SafeArea(
          top: true,
          bottom: true,
          child: Column(
            children: [
              Stack(
                children: [
                  _ResultImage(
                    beforeImg: beforeImg,
                  ),
                  const _CustomLoadingIndicator(),
                ],
              ),
              const Expanded(
                child: _Buttons(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _appbar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        onPressed: () {
          Navigator.popUntil(context, ModalRoute.withName('/editor'));
        },
        icon: const Icon(
          Icons.arrow_back_ios_outlined,
          color: Colors.black,
          size: 24.0,
        ),
      ),
    );
  }
}

class _CustomLoadingIndicator extends ConsumerStatefulWidget {
  const _CustomLoadingIndicator({Key? key}) : super(key: key);

  @override
  ConsumerState<_CustomLoadingIndicator> createState() => _CustomLoadingIndicatorState();
}

class _CustomLoadingIndicatorState extends ConsumerState<_CustomLoadingIndicator>{
  late Timer? _timer;
  int percentage = 0;

  @override
  void initState() {
    super.initState();
    setPercentage();
  }

  @override
  void dispose() {
    if(_timer!=null){
      _timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final resultImgPath = ref.watch(hairEditorResultPathProvider);
    if (resultImgPath != NO_PATH) {
      setState(() {
        percentage = 100;
      });
    }

    return AnimatedOpacity(
      opacity: resultImgPath == NO_PATH ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: Container(
        width: screenW,
        height: screenW,
        color: Colors.black.withOpacity(0.5),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 10,
                    ),
                  ),
                ),
              ],
            ),
            Center(
              child: Text(
                '${percentage.toString()}%',
                style: const TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void setPercentage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    int? waitRank = prefs.getInt('wait_rank');
    String? startTimeTmp = prefs.getString('start_time');
    if (waitRank == null || startTimeTmp == null) {
      /// Todo error
      return;
    }

    final int time = 4 + 4 * waitRank;
    final intervalTime = time * 1000 / 100;
    final startTime = DateTime.parse(startTimeTmp);
    final currentTime = DateTime.now();
    final diff = currentTime.difference(startTime).inMilliseconds;
    if (diff > 0) {
      setState(() {
        percentage = diff ~/ intervalTime >= 100 ? 99 : diff ~/ intervalTime;
      });
    }

    if (percentage != 100) {
      _timer = Timer.periodic(Duration(milliseconds: intervalTime.toInt()), (timer) {
        setState(() {
          if (percentage < 100) {
            if (percentage == 99 && ref.read(hairEditorResultPathProvider) == NO_PATH) {
              return;
            } else {
              percentage += 1;
            }
          }
        });
      });
    }
  }
}

class _ResultImage extends ConsumerStatefulWidget {
  final File beforeImg;

  const _ResultImage({
    required this.beforeImg,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<_ResultImage> createState() => _ResultImageState();
}

class _ResultImageState extends ConsumerState<_ResultImage> with WidgetsBindingObserver{
  bool showDialog = false;

  void checkEditResult() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    Directory dir = await getApplicationDocumentsDirectory();

    String path = '${dir.path}/ResultImages';
    bool hasResultFile = File('$path/resultImg.png').existsSync();

    bool? updated = prefs.getBool('image_updated');
    if(hasResultFile && (updated!=null && updated)){
      ref.read(hairEditorResultPathProvider.notifier).update((state) => '$path/resultImg.png');
    }
  }

  @override
  void initState() {
    super.initState();
    checkEditResult();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    print(state);
    if(state==AppLifecycleState.resumed){
      checkEditResult();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final resultImgPath = ref.watch(hairEditorResultPathProvider);

    if (resultImgPath != NO_PATH) {
      editorPrefsClear();
    }

    return Stack(
      children: [
        SizedBox(
          width: screenW,
          child: Image.file(widget.beforeImg),
        ),
        if (resultImgPath != NO_PATH)
          AnimatedOpacity(
            opacity: resultImgPath == NO_PATH ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 2000),
            child: SizedBox(
              width: screenW,
              child: Image.file(
                File(resultImgPath),
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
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
    );
  }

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
}

class _Buttons extends ConsumerWidget {
  const _Buttons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultImgPath = ref.watch(hairEditorResultPathProvider);

    return AnimatedOpacity(
      opacity: resultImgPath == NO_PATH ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 500),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {},
            child: const CircleButton(
              buttonSize: 75.0,
              buttonColor: LIGHT_GREY,
              iconSize: 40.0,
              iconColor: Colors.black,
              icon: Icons.link_rounded,
              buttonName: '공유',
              buttonNameColor: Colors.black,
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: const CircleButton(
              buttonSize: 75.0,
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
