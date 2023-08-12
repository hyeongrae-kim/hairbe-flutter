import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class BangEditScreen extends StatefulWidget {
  final File imgFile;

  const BangEditScreen({
    required this.imgFile,
    Key? key,
  }) : super(key: key);

  @override
  State<BangEditScreen> createState() => _BangEditScreenState();
}

class _BangEditScreenState extends State<BangEditScreen> with TickerProviderStateMixin {
  final TransformationController _transformationController = TransformationController();

  /// Bang Type Select Row
  /// Todo: Backend 연동 시 수정가능성
  final List<String> bangType = ['ALL', '풀뱅', '소프트 풀뱅', '시스루뱅', '처피뱅', '사이드뱅', '이너뱅', '히피뱅'];
  final List<GlobalKey> typeGlobalKeys = List<GlobalKey>.generate(8, (index) => GlobalKey());

  final List<GlobalKey> bangsGlobalKeys = List<GlobalKey>.generate(5, (index) => GlobalKey());

  String? selectedImage;
  Offset? imagePosition;
  late Offset initPosition;
  double sampleWidth = 390 / 3;
  double sampleAngle = 0.0;
  double angleDelta = 0.0;

  int selectTypeIdx = 0;
  int selectImgIdx = -1;


  bool typeLoading = true;

  @override
  void initState() {
    super.initState();

    /// Todo: screen width 는 initState에 못불러냄. screen width와 사진 width를 구해서 초기 scale 세팅해야함.
    _transformationController.value = Matrix4.identity()..scale(390 / 2316);
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    const double horizontalPad = 16.0;

    return DefaultLayout(
      backgroundColor: Colors.black,
      appbar: AppBar(
        elevation: 0,
        backgroundColor: Colors.black,
        centerTitle: false,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_outlined,
            color: Colors.white,
            size: 24.0,
          ),
        ),
      ),
      child: SafeArea(
        bottom: true,
        top: true,
        child: Column(
          children: [
            const SizedBox(height: 10.0),
            SizedBox(
              width: screenW,
              height: screenW,
              child: Stack(
                children: [
                  Image.file(widget.imgFile),
                  if (selectedImage != null) hairSample(selectedImage!),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 15.0),
                    SizedBox(
                      height: 35.0,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ListView.separated(
                              shrinkWrap: true,
                              scrollDirection: Axis.horizontal,
                              itemCount: bangType.length,
                              itemBuilder: (BuildContext context, int index) {
                                return GestureDetector(
                                  onTap: () {
                                    Scrollable.ensureVisible(typeGlobalKeys[index].currentContext!,
                                        alignment: 0.5, duration: const Duration(milliseconds: 350));
                                    setState(() {
                                      selectTypeIdx = index;
                                    });
                                  },
                                  child: Container(
                                    key: typeGlobalKeys[index],
                                    decoration: index == selectTypeIdx
                                        ? BoxDecoration(
                                            color: PRIMARY_BLUE,
                                            borderRadius: BorderRadius.circular(24.0),
                                          )
                                        : null,
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 15.0),
                                        child: Text(
                                          bangType[index],
                                          style: TextStyle(
                                            fontSize: 17.0,
                                            fontWeight: FontWeight.w500,
                                            color: index == selectTypeIdx ? Colors.white : DARK_GREY,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (BuildContext context, int index) {
                                return const SizedBox(width: 10.0);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15.0),
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () {
                              Scrollable.ensureVisible(bangsGlobalKeys[index].currentContext!,
                                  alignment: 0.5, duration: const Duration(milliseconds: 350));
                              setState(() {
                                selectImgIdx = index;
                                selectedImage = 'asset/img/bang_sample${index+1}.png';
                                imagePosition = Offset(screenW / 3, screenW / 3);
                              });
                            },
                            child: Container(
                              width: screenW/4,
                              key: bangsGlobalKeys[index],
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0), color: selectImgIdx==index ? PRIMARY_BLUE : DARK_GREY,),
                              child: Image.asset('asset/img/bang_sample${index+1}.png', fit: BoxFit.fitWidth,),
                            ),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return const SizedBox(width: 10.0);
                        },
                        itemCount: 5,
                      ),
                    ),
                    const SizedBox(height: 15.0),
                    Container(
                      height: 57.0,
                      padding: const EdgeInsets.symmetric(horizontal: horizontalPad),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: const Center(
                        child: Text(
                          '생성하기',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 17.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Expanded(
            //   child: ListView(
            //     children: [
            //       Row(
            //         children: [
            //           GestureDetector(
            //             onTap: () {
            //               setState(() {
            //                 selectedImage = 'asset/img/bang_sample1.png';
            //                 imagePosition = Offset(screenW / 3, screenW / 3);
            //               });
            //             },
            //             child: Container(
            //               width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //               height: 100.0,
            //               decoration: BoxDecoration(
            //                 color: DARK_GREY,
            //                 borderRadius: BorderRadius.circular(12.0),
            //               ),
            //               child: Image.asset(
            //                 'asset/img/bang_sample1.png',
            //                 fit: BoxFit.fitWidth,
            //               ),
            //             ),
            //           ),
            //           const SizedBox(width: 12.0),
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //             child: Image.asset(
            //               'asset/img/bang_sample2.png',
            //             ),
            //           ),
            //           const SizedBox(width: 12.0),
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //             child: Image.asset(
            //               'asset/img/bang_sample3.png',
            //             ),
            //           ),
            //         ],
            //       ),
            //       const SizedBox(height: 16.0),
            //       Row(
            //         children: [
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //             child: Image.asset(
            //               'asset/img/bang_sample4.png',
            //             ),
            //           ),
            //           const SizedBox(width: 12.0),
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //             child: Image.asset(
            //               'asset/img/bang_sample5.png',
            //             ),
            //           ),
            //           const SizedBox(width: 12.0),
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //           ),
            //         ],
            //       ),
            //       const SizedBox(height: 16.0),
            //       Row(
            //         children: [
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //           ),
            //           const SizedBox(width: 12.0),
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //           ),
            //           const SizedBox(width: 12.0),
            //           Container(
            //             width: (screenW - horizontalPad * 2 - 12 * 2) / 3,
            //             height: 100.0,
            //             decoration: BoxDecoration(
            //               color: DARK_GREY,
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //           ),
            //         ],
            //       ),
            //     ],
            //   ),
            // ),
            // const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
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
                imagePosition = Offset(imagePosition!.dx + dx, imagePosition!.dy + dy);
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
                        imagePosition = Offset(imagePosition!.dx - details.delta.dx, imagePosition!.dy - details.delta.dy);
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
                        editButtonSize / 2 + editButtonSize / 2 + sampleWidth / 2,
                        (sampleWidth / 581 / 554) + (elementMarginSize / 2),
                      );
                      final offsetFromCenter = details.localFocalPoint - center;
                      setState(() {
                        angleDelta = sampleAngle - offsetFromCenter.direction;
                      });
                    },
                    onScaleUpdate: (details) {
                      final center = Offset(
                        editButtonSize / 2 + editButtonSize / 2 + sampleWidth / 2,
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
}
