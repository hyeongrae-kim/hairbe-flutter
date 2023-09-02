import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:image/image.dart' as img;


class BangEditScreen extends StatefulWidget {
  final File imgFile;
  final int originUserImgWidth;
  final int originUserImgHeight;
  final double userImageRatio;

  const BangEditScreen({
    required this.imgFile,
    required this.originUserImgWidth,
    required this.originUserImgHeight,
    required this.userImageRatio,
    Key? key,
  }) : super(key: key);

  @override
  State<BangEditScreen> createState() => _BangEditScreenState();
}

class _BangEditScreenState extends State<BangEditScreen> with TickerProviderStateMixin {
  // final TransformationController _transformationController = TransformationController();

  /// Bang Type Select Row
  final List<String> bangType = ['ALL', '풀뱅', '소프트 풀뱅', '시스루뱅', '처피뱅', '사이드뱅', '이너뱅', '히피뱅'];

  /// Bang Card Information for 중간평가
  final List<String> bangCardName = ['풀뱅 #1', '풀뱅 #2', '소프트풀뱅 #1', '소프트풀뱅 #2', '시스루뱅 #1'];
  final List<Color> bangCardColor = [Color(0xFFC89D9D), Color(0xFFC89D9D), Color(0xFFB2D1DD), Color(0xFFB2D1DD), Color(0xFFE4BAC5)];

  /// Bang Type, Image keys
  final List<GlobalKey> typeGlobalKeys = List<GlobalKey>.generate(8, (index) => GlobalKey());
  final List<GlobalKey> bangsGlobalKeys = List<GlobalKey>.generate(5, (index) => GlobalKey());

  /// Bang Image Edit 조작 변수
  late Offset bangImgPosition = Offset.zero;
  late double bangImgOriginWidth;
  late double bangImgOriginHeight;
  late double bangImgWidth;
  late double bangImgHeight;
  late double bangImgRatio;
  late Offset bangImgCenter = Offset.zero;
  late Offset bangImgPastOffset;

  /// 사람 얼굴 위에 앞머리 스티커 붙인 이미지
  late Uint8List userInteractionImage;

  double bangImgAngle = 0;

  /// 선택된 img asset path
  String? selectedImage;

  /// 선택중인 bang type idx
  int selectTypeIdx = 0;

  /// 선택중인 bang img idx
  int selectImgIdx = -1;

  /// bang img를 선택해서 size, rotate를 편집중인 상태
  bool toggleBangImg = false;

  bool isLoading = false;
  bool isResult = false;

  bool _showDialog = false;

  @override
  void initState() {
    super.initState();
    // _transformationController.value = Matrix4.identity()..scale(390 / 2316);
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    final topSpace = AppBar().preferredSize.height + MediaQuery.of(context).padding.top + 10.0; // 10.0 -> Container size top of image

    const double horizontalPad = 16.0;

    var radius = sqrt(pow(bangImgPosition.dy + 12 - bangImgCenter.dy, 2) + pow(bangImgPosition.dx + 12 - bangImgCenter.dx, 2));
    var initialAngle = atan2(bangImgPosition.dy + 12 - bangImgCenter.dy, bangImgPosition.dx + 12 - bangImgCenter.dx);
    var space = 10;

    var leftTopPosY = radius * sin(bangImgAngle + initialAngle) + bangImgCenter.dy;
    var leftTopPosX = radius * cos(bangImgAngle + initialAngle) + bangImgCenter.dx;

    // var bottomRightPosY = radius*sin(bangImgAngle+initialAngle+pi) + bangImgCenter.dy+space;
    // var bottomRightPosX = radius*cos(bangImgAngle+initialAngle+pi) + bangImgCenter.dx+space;

    Widget renderMainImage() {
      if (isResult && !isLoading) {
        return ShowResult(userInteractionImage: userInteractionImage, width: screenW, height: screenW);
      } else {
        return GestureDetector(
          onTap: () {
            setState(() {
              toggleBangImg = false;
            });
          },
          child: SizedBox(
            width: screenW,
            height: screenW,
            child: Stack(
              children: [
                Image.file(widget.imgFile),
                if (selectedImage != null) hairSample(selectedImage!, bangImgWidth, bangImgHeight, topSpace),
                // Positioned(top: leftTopPosY, left: leftTopPosX, child: Container(width: 5.0, height: 5.0, color: Colors.blue,),),
                // Positioned(top: bangImgCenter.dy, left: bangImgCenter.dx, child: Container(color: Colors.yellow,width: 5.0, height: 5.0,),),
              ],
            ),
          ),
        );
      }
    }

    void _showSaveDialog() {
      setState(() {
        _showDialog = true;
      });

      // Wait for a certain duration before hiding the dialog
      Future.delayed(Duration(seconds: 2), () {
        setState(() {
          _showDialog = false;
        });
      });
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
        actions: isResult
            ? [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showSaveDialog();
                    });
                  },
                  icon: const Icon(
                    Icons.save_alt_rounded,
                    color: Colors.white,
                    size: 28.0,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.link_rounded,
                    color: Colors.white,
                    size: 28.0,
                  ),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          SafeArea(
            bottom: true,
            top: true,
            left: false,
            right: false,
            child: Column(
              children: [
                const SizedBox(height: 10.0),
                // /// Image Edit 영역
                // if (!isResult)
                //   GestureDetector(
                //     onTap: () {
                //       setState(() {
                //         toggleBangImg = false;
                //       });
                //     },
                //     child: SizedBox(
                //       width: screenW,
                //       height: screenW,
                //       child: Stack(
                //         children: [
                //           Image.file(widget.imgFile),
                //           if (selectedImage != null) hairSample(selectedImage!, bangImgWidth, bangImgHeight, topSpace),
                //           // Positioned(top: leftTopPosY, left: leftTopPosX, child: Container(width: 5.0, height: 5.0, color: Colors.blue,),),
                //           // Positioned(top: bangImgCenter.dy, left: bangImgCenter.dx, child: Container(color: Colors.yellow,width: 5.0, height: 5.0,),),
                //         ],
                //       ),
                //     ),
                //   ),
                // AnimatedCrossFade(
                //   firstChild: GestureDetector(
                //     onTap: () {
                //       setState(() {
                //         toggleBangImg = false;
                //       });
                //     },
                //     child: SizedBox(
                //       width: screenW,
                //       height: screenW,
                //       child: Stack(
                //         children: [
                //           Image.file(widget.imgFile),
                //           if (selectedImage != null) hairSample(selectedImage!, bangImgWidth, bangImgHeight, topSpace),
                //           // Positioned(top: leftTopPosY, left: leftTopPosX, child: Container(width: 5.0, height: 5.0, color: Colors.blue,),),
                //           // Positioned(top: bangImgCenter.dy, left: bangImgCenter.dx, child: Container(color: Colors.yellow,width: 5.0, height: 5.0,),),
                //         ],
                //       ),
                //     ),
                //   ),
                //   secondChild: SizedBox(
                //     width: screenW,
                //     height: screenW,
                //     child: Image.asset('asset/img/bang_result_sample.png', fit: BoxFit.fitWidth,),
                //   ),
                //   firstCurve: Curves.,
                //   secondCurve: Curves.easeIn,
                //   crossFadeState: isResult ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                //   duration: const Duration(seconds: 1),
                // ),
                renderMainImage(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 15.0),

                        /// Bang Type Select 영역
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
                                                fontSize: 15.0,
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
                                    return const SizedBox(width: 1.0);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15.0),

                        /// Bang Images 영역
                        SizedBox(
                          height: 120.0,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (BuildContext context, int index) {
                              return GestureDetector(
                                onTap: () async {
                                  Scrollable.ensureVisible(bangsGlobalKeys[index].currentContext!,
                                      alignment: 0.5, duration: const Duration(milliseconds: 350));

                                  Size size = await getImageSize('asset/img/bang_sample${index + 1}.png');
                                  double originBangImgWidth = size.width;
                                  double originBangImgHeight = size.height;

                                  setState(() {
                                    bangImgOriginWidth = originBangImgWidth;
                                    bangImgOriginHeight = originBangImgHeight;
                                    bangImgWidth = screenW / 3;
                                    bangImgRatio = (screenW / 3) / originBangImgWidth;
                                    bangImgHeight = originBangImgHeight * bangImgRatio;
                                    bangImgAngle = 0;
                                    if (originBangImgHeight * bangImgRatio > screenW) {
                                      bangImgHeight = screenW / 3;
                                      bangImgRatio = (screenW / 3) / originBangImgHeight;
                                      bangImgWidth = originBangImgWidth * bangImgRatio;
                                    }

                                    selectImgIdx = index;
                                    selectedImage = 'asset/img/bang_sample${index + 1}.png';
                                    bangImgPosition = Offset(screenW / 3, screenW / 3);
                                    toggleBangImg = true;
                                  });
                                },
                                child: Container(
                                  width: 90.0,
                                  height: 120.0,
                                  key: bangsGlobalKeys[index],
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4.0),
                                  ),
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4.0),
                                        child: Image.asset(
                                          'asset/img/bang_card${index + 1}.jpeg',
                                          fit: BoxFit.fitHeight,
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        child: Container(
                                          width: 90.0,
                                          height: 24.0,
                                          decoration: BoxDecoration(
                                            color: bangCardColor[index],
                                            borderRadius: const BorderRadius.only(
                                              bottomRight: Radius.circular(4.0),
                                              bottomLeft: Radius.circular(4.0),
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              bangCardName[index],
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12.0,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (selectImgIdx == index)
                                        Container(
                                          decoration: BoxDecoration(
                                            color: PRIMARY_BLUE.withOpacity(0.5),
                                            borderRadius: BorderRadius.circular(4.0),
                                          ),
                                          child: const Center(
                                            child: Icon(
                                              Icons.check_rounded,
                                              size: 24.0,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (BuildContext context, int index) {
                              return const SizedBox(width: 10.0);
                            },
                            itemCount: 5,
                          ),
                        ),
                        const SizedBox(height: 5.0),
                        Expanded(child: Container()),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () {},
                              child: const Text(
                                '앨범',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17.0,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(),
                            ),
                            TextButton(
                              onPressed: () async {
                                if (selectedImage == null) {
                                  return;
                                }
                                setState(() {
                                  toggleBangImg = false;
                                  selectImgIdx = -1;
                                  isLoading = true;
                                });
                                await Future.delayed(const Duration(seconds: 4));

                                final ByteData data = await rootBundle.load(selectedImage!);
                                img.Image? bangImageMemory = img.decodeImage(data.buffer.asUint8List());
                                img.Image? userImageMemory = img.decodeImage(widget.imgFile.readAsBytesSync());
                                if (bangImageMemory == null || userImageMemory == null) {
                                  /// Todo: error 처리하기
                                  return;
                                }

                                /// calculate ratio
                                double ratio = widget.originUserImgWidth / screenW;

                                /// rotate
                                double degree = bangImgAngle * (180 / pi);
                                img.Image bangRotateImageMemory = img.copyRotate(bangImageMemory, angle: degree);

                                /// image를 rotate를 하고 나면 width, height에 오차가 발생함. 이를 해결하기 위해 만듬.
                                double tmpPosX = bangImgWidth - bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth);
                                double tmpPosY = bangImgHeight - bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight);

                                /// 흰 바탕에 앞머리만 있는 사진 생성. margin_size = 12, storke_szie = 2 기준으로 생성
                                img.Image diffusionImage = img.Image(
                                  width: widget.originUserImgWidth,
                                  height: widget.originUserImgHeight,
                                );
                                img.fill(diffusionImage, color: img.ColorFloat32.rgb(255, 255, 255));
                                img.compositeImage(
                                  diffusionImage,
                                  bangRotateImageMemory,
                                  dstW: ((bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth) - 4) * ratio).toInt(), // strokeSize/2 *2
                                  dstH: ((bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight) - 4) * ratio).toInt(),
                                  dstX: ((bangImgPosition.dx + tmpPosX / 2 + 14) * ratio).toInt(), // strokeSize/2+marginSize
                                  dstY: ((bangImgPosition.dy + tmpPosY / 2 + 14) * ratio).toInt(),
                                );

                                final originalImg = img.encodeJpg(userImageMemory);

                                /// 기존 이미지에 앞머리를 합체한 사진 생성. margin_size = 12, storke_szie = 2 기준으로 생성
                                img.compositeImage(
                                  userImageMemory,
                                  bangRotateImageMemory,
                                  dstW: ((bangRotateImageMemory.width * (bangImgWidth / bangImgOriginWidth) - 4) * ratio).toInt(), // strokeSize/2 *2
                                  dstH: ((bangRotateImageMemory.height * (bangImgHeight / bangImgOriginHeight) - 4) * ratio).toInt(),
                                  dstX: ((bangImgPosition.dx + tmpPosX / 2 + 14) * ratio).toInt(), // strokeSize/2+marginSize
                                  dstY: ((bangImgPosition.dy + tmpPosY / 2 + 14) * ratio).toInt(),
                                );

                                final cannyImg = img.encodeJpg(diffusionImage);
                                final maskImg = img.encodeJpg(userImageMemory);

                                setState(() {
                                  /// 기존 사진에 앞머리 병합한 사진
                                  userInteractionImage = img.encodeJpg(userImageMemory);
                                  isLoading = false;
                                  isResult = true;
                                });

                                // if (context.mounted) {
                                //   Navigator.of(context).push(
                                //     MaterialPageRoute(
                                //       builder: (context) {
                                //         return EditResultScreen(
                                //           resultImgFile: onlyBangImage,
                                //         );
                                //       },
                                //     ),
                                //   );
                                // }
                              },
                              child: const Text(
                                '생성',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17.0,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 24.0,
            left: screenW / 2 - 64,
            child: AnimatedOpacity(
              opacity: _showDialog ? 1.0 : 0.0,
              duration: Duration(milliseconds: 600,),
              curve: _showDialog ? Curves.easeIn : Curves.easeOut,
              child: saveDialog(),
            ),
          ),
        ],
      ),
    );
  }

  Future<Size> getImageSize(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Completer<Size> completer = Completer();

    // Load the image using Image widget
    final Image image = Image.memory(Uint8List.view(data.buffer));

    // Add a listener to the image stream to get the image dimensions
    image.image.resolve(const ImageConfiguration()).addListener(ImageStreamListener((ImageInfo info, bool _) {
      completer.complete(Size(
        info.image.width.toDouble(),
        info.image.height.toDouble(),
      ));
    }));

    return completer.future;
  }

  Widget hairSample(String selectImage, double imgWidth, double imgHeight, double topSpace) {
    /// margin size -> position에 영향미침
    /// border -> bang image size에 영향미침
    const editButtonSize = 24.0;
    const editIconSize = 16.0;
    const elementMarginSize = editButtonSize / 2;
    // const elementPaddingSize = editIconSize / 6;
    // const miniSizeButtonSize = 8.0;
    const borderWidth = 2.0;

    return Positioned(
      left: bangImgPosition.dx,
      top: bangImgPosition.dy,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..rotateZ(bangImgAngle),
        child: GestureDetector(
          onTap: () {
            setState(() {
              toggleBangImg = true;
            });
          },
          onScaleStart: (details) {
            setState(() {
              if (!toggleBangImg) toggleBangImg = true;
              bangImgPastOffset = details.focalPoint;
              bangImgCenter =
                  Offset(bangImgPosition.dx + bangImgWidth / 2 + elementMarginSize, bangImgPosition.dy + bangImgHeight / 2 + elementMarginSize);
            });
          },
          onScaleUpdate: (details) {
            final dx = details.focalPoint.dx - bangImgPastOffset.dx;
            final dy = details.focalPoint.dy - bangImgPastOffset.dy;
            setState(() {
              if (!toggleBangImg) toggleBangImg = true;
              bangImgCenter = Offset(
                  bangImgPosition.dx + dx + bangImgWidth / 2 + elementMarginSize, bangImgPosition.dy + dy + bangImgHeight / 2 + elementMarginSize);
              bangImgPosition = Offset(bangImgPosition.dx + dx, bangImgPosition.dy + dy);
              bangImgPastOffset = details.focalPoint;
            });
          },
          child: Stack(
            children: [
              /// Hair Image
              Container(
                margin: const EdgeInsets.all(elementMarginSize),
                width: bangImgWidth,
                height: bangImgHeight,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: toggleBangImg ? Colors.white : Colors.transparent,
                    width: borderWidth,
                  ),
                ),
                child: Image.asset(
                  selectedImage!,
                  width: bangImgWidth,
                  height: bangImgHeight,
                  fit: BoxFit.fill,
                ),
              ),

              /// Close Button
              Positioned(
                left: 0,
                child: Offstage(
                  offstage: !toggleBangImg,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedImage = null;
                        selectImgIdx = -1;
                        toggleBangImg = false;
                      });
                    },
                    child: Container(
                      width: editButtonSize,
                      height: editButtonSize,
                      decoration: const BoxDecoration(
                        color: DARK_GREY,
                        shape: BoxShape.circle,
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

              /// Sizing and Rotate button
              Positioned(
                right: 0,
                bottom: 0,
                child: Offstage(
                  offstage: !toggleBangImg,
                  child: GestureDetector(
                    onPanStart: (details) {
                      setState(() {
                        bangImgCenter = Offset(
                            bangImgPosition.dx + bangImgWidth / 2 + elementMarginSize, bangImgPosition.dy + bangImgHeight / 2 + elementMarginSize);
                        bangImgPastOffset = Offset(details.globalPosition.dx, details.globalPosition.dy - topSpace);
                      });
                    },
                    onPanUpdate: (details) {
                      /// Resize
                      Offset bangImgNewOffset = Offset(details.globalPosition.dx, details.globalPosition.dy - topSpace);
                      double pastDist = (bangImgCenter - bangImgPastOffset).distance;
                      double newDist = (bangImgCenter - bangImgNewOffset).distance;

                      double newWidth = bangImgWidth * (newDist / pastDist);
                      double newHeight = bangImgHeight * (newDist / pastDist);

                      double newPositionX = bangImgPosition.dx - (newWidth - bangImgWidth) / 2;
                      double newPositionY = bangImgPosition.dy - (newHeight - bangImgHeight) / 2;

                      /// Rotate
                      // Calculate vectors relative to a
                      final vectorB = Offset(bangImgNewOffset.dx - bangImgCenter.dx, bangImgNewOffset.dy - bangImgCenter.dy);
                      final vectorC = Offset(bangImgPastOffset.dx - bangImgCenter.dx, bangImgPastOffset.dy - bangImgCenter.dy);

                      // Calculate angles of vectors relative to a
                      final angleB = atan2(vectorB.dy, vectorB.dx);
                      final angleC = atan2(vectorC.dy, vectorC.dx);

                      // Calculate the angle between vectors b and c centered on point a
                      var angleBetweenBC = angleC - angleB;

                      // Ensure the angle is between 0 and 2π (radians)
                      if (angleBetweenBC < 0) {
                        angleBetweenBC += 2 * pi;
                      }

                      // Calculate the angle between vectors b and c centered on point a
                      final newAngle = angleC - angleB;

                      /// Update position, size, angle
                      setState(() {
                        bangImgPosition = Offset(newPositionX, newPositionY);
                        bangImgWidth = newWidth;
                        bangImgHeight = newHeight;
                        bangImgPastOffset = bangImgNewOffset;
                        bangImgAngle -= newAngle;
                        bangImgCenter = Offset(newPositionX + newWidth / 2 + elementMarginSize, newPositionY + newHeight / 2 + elementMarginSize);
                      });
                    },
                    child: Container(
                      width: editButtonSize,
                      height: editButtonSize,
                      decoration: const BoxDecoration(
                        color: PRIMARY_BLUE,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          // 크기 조정 버튼
                          Icons.zoom_out_map_rounded,
                          color: Colors.white,
                          size: editIconSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // /// top height size Button
              // Positioned(
              //   top: elementMarginSize-(borderWidth/2+(miniSizeButtonSize/2)/2),
              //   left: bangImgWidth/2+elementMarginSize/2,
              //   child: GestureDetector(
              //     onScaleStart: (details){
              //       setState(() {
              //         bangImgPastOffset = Offset(details.focalPoint.dx, details.focalPoint.dy-topSpace);
              //         double pointToTopCenter = (Offset(leftTopPosX, leftTopPosY)-bangImgPastOffset).distance;
              //       });
              //     },
              //     onScaleUpdate: (details){
              //       Offset newOffset = Offset(details.focalPoint.dx, details.focalPoint.dy-topSpace);
              //       double diffHeight = (newOffset-bangImgCenter).distance - (bangImgPastOffset-bangImgCenter).distance;
              //
              //       double dist = (bangImgPastOffset-newOffset).distance;
              //
              //       var radius = sqrt(pow(imagePosition.dy - bangImgCenter.dy, 2) + pow(imagePosition.dx - bangImgCenter.dx, 2));
              //       var initialAngle = atan2(imagePosition.dy - bangImgCenter.dy, imagePosition.dx - bangImgCenter.dx);
              //       var space = 10;
              //
              //       var leftTopPosY = radius*sin(bangImgAngle+initialAngle) + bangImgCenter.dy;
              //       var leftTopPosX = radius*cos(bangImgAngle+initialAngle) + bangImgCenter.dx;
              //
              //
              //
              //       setState(() {
              //         bangImgPastOffset = newOffset;
              //         bangImgHeight = bangImgHeight+diffHeight;
              //         bangImgRatio = bangImgHeight/bangImgOriginHeight;
              //         imagePosition = Offset(imagePosition.dx, imagePosition.dy-diffHeight);
              //         bangImgCenter = Offset(imagePosition.dx+imgWidth/2+10, imagePosition.dy+imgHeight/2+10);
              //       });
              //     },
              //     child: Container(
              //       width: miniSizeButtonSize,
              //       height: miniSizeButtonSize,
              //       decoration: const BoxDecoration(
              //         shape: BoxShape.circle,
              //         color: Colors.white,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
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
