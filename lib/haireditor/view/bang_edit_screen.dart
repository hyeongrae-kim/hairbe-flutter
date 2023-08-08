import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class BangEditScreen extends StatefulWidget {
  const BangEditScreen({Key? key}) : super(key: key);

  @override
  State<BangEditScreen> createState() => _BangEditScreenState();
}

class _BangEditScreenState extends State<BangEditScreen>
    with TickerProviderStateMixin {
  final TransformationController _transformationController =
      TransformationController();

  String? selectedImage;
  Offset? imagePosition;
  late Offset initPosition;
  double sampleWidth = 390 / 3;
  double sampleAngle = 0.0;
  double angleDelta = 0.0;

  @override
  void initState() {
    super.initState();

    /// Todo: screen width 는 initState에 못불러냄. screen width와 사진 width를 구해서 초기 scale 세팅해야함.
    _transformationController.value = Matrix4.identity()..scale(390 / 2316);
  }

  Widget hairSample(String selectImage) {
    const editButtonSize = 32.0;
    const editIconSize = 24.0;
    const elementMarginSize = editIconSize / 2;
    const elementPaddingSize = editIconSize / 6;
    final screenW = MediaQuery.of(context).size.width;

    /// Todo : 머리가 제대로 선택 되었을 때 true인 값. gestureDetector 신경써서 고칠 것
    const toggle = true;

    return Positioned(
      left: imagePosition!.dx,
      top: imagePosition!.dy,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..scale(1.0)
          ..rotateZ(sampleAngle),
        child: GestureDetector(
          onScaleStart: (details) {
            if (toggle) {
              setState(() {
                initPosition = details.focalPoint;
              });
            }
          },
          onScaleUpdate: (details) {
            if (toggle) {
              final dx = details.focalPoint.dx - initPosition.dx;
              final dy = details.focalPoint.dy - initPosition.dy;
              setState(() {
                imagePosition =
                    Offset(imagePosition!.dx + dx, imagePosition!.dy + dy);
                initPosition = details.focalPoint;
              });
            }
          },
          child: Stack(
            children: [
              /// Hair Image
              Container(
                margin: const EdgeInsets.all(elementMarginSize),
                padding: const EdgeInsets.all(elementPaddingSize),
                width: sampleWidth,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: toggle ? Colors.black : Colors.transparent,
                  ),
                ),
                child: Image.asset(selectedImage!),
              ),

              /// Close Button
              Positioned(
                right: 0,
                child: Offstage(
                  offstage: !toggle,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedImage = null;
                      });
                    },
                    child: Container(
                      width: editButtonSize,
                      height: editButtonSize,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: editIconSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              /// size button
              Positioned(
                right: 0,
                bottom: 0,
                child: Offstage(
                  offstage: !toggle,
                  child: GestureDetector(
                    onPanUpdate: (DragUpdateDetails details) {
                      setState(() {
                        // 위치 변경
                        imagePosition = Offset(
                            imagePosition!.dx - details.delta.dx,
                            imagePosition!.dy - details.delta.dy);
                        // 사이즈 변경
                        sampleWidth += details.delta.dx * 2.1;
                      });
                    },
                    child: Container(
                      width: editButtonSize,
                      height: editButtonSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black,
                            blurRadius: 1.65,
                          ),
                        ],
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: const Center(
                        child: Icon(
                          // 크기 조정 버튼
                          Icons.zoom_out_map,
                          color: Colors.black,
                          size: editIconSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              /// Rotate Button
              Positioned(
                child: Offstage(
                  offstage: !toggle,
                  child: GestureDetector(
                    onScaleStart: (details) {
                      final center = Offset(
                        editButtonSize / 2 +
                            editButtonSize / 2 +
                            sampleWidth / 2,
                        (sampleWidth / 581 / 554) + (elementMarginSize / 2),
                      );
                      final offsetFromCenter = details.localFocalPoint - center;
                      setState(() {
                        angleDelta = sampleAngle - offsetFromCenter.direction;
                      });
                    },
                    onScaleUpdate: (details) {
                      final center = Offset(
                        editButtonSize / 2 +
                            editButtonSize / 2 +
                            sampleWidth / 2,
                        (sampleWidth / 581 / 554) + (elementMarginSize / 2),
                      );
                      final offsetFromCenter = details.localFocalPoint - center;

                      setState(() {
                        sampleAngle = offsetFromCenter.direction + angleDelta;
                      });
                    },
                    onScaleEnd: (_) {},
                    child: Container(
                      width: editButtonSize,
                      height: editButtonSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black,
                            blurRadius: 1.65,
                          ),
                        ],
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: const Center(
                        child: Icon(
                          // 회전 버튼
                          Icons.rotate_right,
                          color: Colors.black,
                          size: editIconSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topSpace = kToolbarHeight + MediaQuery.of(context).padding.top;
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    const double horizontalPad = 16.0;

    return DefaultLayout(
      backgroundColor: Colors.white,
      appbar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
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
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: screenW,
              height: screenW,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    child: SizedBox(
                      width: screenW,
                      height: screenW,
                      child: InteractiveViewer(
                        constrained: false,
                        scaleEnabled: true,
                        transformationController: _transformationController,
                        minScale: 0.1,
                        maxScale: 1.0,
                        child: Image.asset(
                          'asset/img/bang_edit_sample.jpeg',
                          // fit: BoxFit.fitWidth,
                        ),
                      ),
                    ),
                  ),
                  if (selectedImage != null) hairSample(selectedImage!)
                ],
              ),
            ),
            const SizedBox(height: 16.0),
            Container(
              height: 57.0,
              padding: const EdgeInsets.symmetric(horizontal: horizontalPad),
              decoration: BoxDecoration(
                color: PRIMARY_BLUE,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Center(
                child: Text(
                  '생성하기',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17.0,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: ListView(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedImage = 'asset/img/bang_sample1.png';
                            imagePosition = Offset(screenW / 3, screenW / 3);
                          });
                        },
                        child: Container(
                          width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                          height: 100.0,
                          decoration: BoxDecoration(
                            color: DARK_GREY,
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Image.asset(
                            'asset/img/bang_sample1.png',
                            fit: BoxFit.fitWidth,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Image.asset(
                          'asset/img/bang_sample2.png',
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Image.asset(
                          'asset/img/bang_sample3.png',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                  Row(
                    children: [
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Image.asset(
                          'asset/img/bang_sample4.png',
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Image.asset(
                          'asset/img/bang_sample5.png',
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                  Row(
                    children: [
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
                        height: 100.0,
                        decoration: BoxDecoration(
                          color: DARK_GREY,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }
}
