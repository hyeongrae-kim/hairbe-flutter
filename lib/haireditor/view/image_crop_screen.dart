import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/const/ai_img_values.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/haireditor/provider/crop_image_provider.dart';
import 'package:hairbe_front/haireditor/view/bang_edit_screen.dart';
import 'package:image/image.dart' as img;

import '../component/image_crop_grid_painter.dart';

class ImageCropScreen extends ConsumerStatefulWidget {
  final File imgFile;

  const ImageCropScreen({
    required this.imgFile,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends ConsumerState<ImageCropScreen> {
  GlobalKey key1 = GlobalKey();
  GlobalKey key2 = GlobalKey();

  late double imgWidth;
  late double imgHeight;
  late double imgRatio;

  /// cropPos = crop grid의 좌표
  late double cropPosX;
  late double cropPosY;

  /// cropSize = crop grid의 width==height 길이
  late double cropSize;

  /// dragPos = crop grid 위치 조절 시 이동 시작 좌표
  late double dragPosX;
  late double dragPosY;

  /// sizePos = crop grid 사이즈 조절 시 이동 시작 좌표
  late double sizePosX;
  late double sizePosY;

  late Size topWidgetSize;
  late Size bottomWidgetSize;

  bool isReSizing = false;
  bool loading = true;
  bool loadingImg = true;

  String? errorState;

  @override
  void initState() {
    super.initState();
    logScreenView('ImageCropScreen');

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      getSize();
    });
  }

  Future<void> getSize() async {
    Size size1;
    Size size2;
    if (key1.currentContext != null) {
      final RenderBox renderBox = key1.currentContext!.findRenderObject() as RenderBox;
      size1 = renderBox.size;
    } else {
      showErrorDialog(context, '이미지 불러오기를 실패하였습니다.');
      setState(() {
        loading = false;
      });
      return;
    }
    if (key2.currentContext != null) {
      final RenderBox renderBox = key2.currentContext!.findRenderObject() as RenderBox;
      size2 = renderBox.size;
    } else {
      showErrorDialog(context, '이미지 불러오기를 실패하였습니다.');
      setState(() {
        loading = false;
      });
      return;
    }

    final double screenW = MediaQuery.of(context).size.width;
    final double screenH = MediaQuery.of(context).size.height;
    final double padTop = MediaQuery.of(context).padding.top;
    final double padBottom = MediaQuery.of(context).padding.bottom;

    var decodedImage = await decodeImageFromList(widget.imgFile.readAsBytesSync());

    double originImgWidth = decodedImage.width.toDouble();
    double originImgHeight = decodedImage.height.toDouble();
    double maxHeight = screenH - (size1.height + size2.height + padTop + padBottom + 32.0);

    double newWidth = screenW - 48;
    double ratio = newWidth / originImgWidth;
    double newHeight = originImgHeight * (ratio);

    if (newHeight > maxHeight - 20) {
      newHeight = maxHeight - 20;
      newWidth = originImgWidth * (newHeight / originImgHeight);
      ratio = newHeight / originImgHeight;
    }

    setState(() {
      topWidgetSize = size1;
      bottomWidgetSize = size2;
      imgWidth = newWidth;
      imgHeight = newHeight;
      imgRatio = ratio;

      cropSize = min(newWidth, newHeight);
      if (newWidth == newHeight) {
        cropPosX = 0;
        cropPosY = 0;
      } else if (cropSize == newWidth) {
        cropPosX = 0;
        cropPosY = (newHeight - newWidth) / 2;
      } else {
        cropPosX = (newWidth - newHeight) / 2;
        cropPosY = 0;
      }
      loading = false;
      loadingImg = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double screenH = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: DefaultLayout(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            SafeArea(
              bottom: true,
              top: true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 32.0),
                      Container(
                        key: key1,
                        child: const Text(
                          '1:1 비율로\n사진을 잘라주세요!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17.0,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!loadingImg) renderImg(screenW),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    key: key2,
                    children: [
                      IconButton(
                        onPressed: () {
                          if(loading){
                            return;
                          }
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 24.0,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        '자르기',
                        style: TextStyle(
                          fontSize: 17.0,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          if(loading){
                            return;
                          }
                          setState(() {
                            loading = true;
                          });
                          try{
                            img.Image? cropImg = img.decodeImage(widget.imgFile.readAsBytesSync());
                            if (cropImg == null) {
                              showErrorDialog(context, '이미지 불러오기를 실패하였습니다.');
                              setState(() {
                                loading = false;
                              });
                              return;
                            }

                            /// image crop 후 512*512로 리사이즈
                            cropImg = img.copyCrop(
                              cropImg,
                              x: cropPosX ~/ imgRatio,
                              y: cropPosY ~/ imgRatio,
                              width: cropSize ~/ imgRatio,
                              height: cropSize ~/ imgRatio,
                            );
                            cropImg = img.copyResize(cropImg, width: IMG_RESIZE_SIZE, height: IMG_RESIZE_SIZE);
                            Uint8List cropImgRawData = img.encodePng(cropImg);
                            ref.read(cropImageProvider.notifier).update((state) => cropImgRawData);

                            if (context.mounted) {
                              Navigator.of(context).pushNamed('/hair_editor');
                              // Navigator.of(context).push(
                              //   MaterialPageRoute(
                              //     builder: (context) {
                              //       return BangEditScreen(
                              //         // cropImgRawData: cropImgRawData,
                              //         // userImageRatio: imgRatio,
                              //       );
                              //     },
                              //   ),
                              // );
                            }
                            setState(() {
                              loading = false;
                            });
                          } catch(e){
                            showErrorDialog(context, '이미지 불러오기를 실패하였습니다.');
                            setState(() {
                              loading = false;
                            });
                            return;
                          }
                        },
                        icon: const Icon(
                          Icons.check_rounded,
                          size: 24.0,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                ],
              ),
            ),
            if(!loadingImg && loading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget renderImg(double screenW) {
    const double vertexSize = 25.0;

    return SizedBox(
      width: imgWidth,
      height: imgHeight,
      child: Stack(
        children: [
          SizedBox(
            width: screenW,
            child: Image.file(
              widget.imgFile,
              fit: BoxFit.fitWidth,
            ),
          ),
          CustomPaint(
            painter: ImageCropPainter(
              imageW: imgWidth,
              imageH: imgHeight,
              gridW: cropSize,
              gridH: cropSize,
              posX: cropPosX,
              posY: cropPosY,
            ),
          ),
          Positioned(
            top: cropPosY,
            left: cropPosX,
            child: GestureDetector(
              onScaleStart: (details) {
                setState(() {
                  isReSizing = true;
                  dragPosX = details.focalPoint.dx;
                  dragPosY = details.focalPoint.dy;
                });
              },
              onScaleUpdate: (details) {
                Offset updatePos = details.focalPoint;

                setState(() {
                  cropPosX += updatePos.dx - dragPosX;
                  if (cropPosX < 0) {
                    cropPosX = 0;
                  } else if (cropPosX > imgWidth - cropSize) {
                    cropPosX = imgWidth - cropSize;
                  }
                  cropPosY += updatePos.dy - dragPosY;
                  if (cropPosY < 0) {
                    cropPosY = 0;
                  } else if (cropPosY > imgHeight - cropSize) {
                    cropPosY = imgHeight - cropSize;
                  }

                  dragPosX = updatePos.dx;
                  dragPosY = updatePos.dy;
                });
              },
              onScaleEnd: (details) {
                setState(() {
                  isReSizing = false;
                });
              },
              child: Container(
                width: cropSize,
                height: cropSize,
                color: Colors.transparent,
              ),
            ),
          ),

          /// Top Left Vertex
          Positioned(
            top: cropPosY,
            left: cropPosX,
            child: GestureDetector(
              onScaleStart: (details) {
                setState(() {
                  isReSizing = true;
                  sizePosX = details.focalPoint.dx;
                  sizePosY = details.focalPoint.dy;
                });
              },
              onScaleUpdate: (details) {
                double updatePosX = details.focalPoint.dx;
                double updatePosY = details.focalPoint.dy;

                double diffX = sizePosX - updatePosX;
                double diffY = sizePosY - updatePosY;
                double diff = diffX.abs() > diffY.abs() ? diffX : diffY;

                setState(() {
                  sizePosX = updatePosX;
                  sizePosY = updatePosY;
                  if (cropPosX - diff < 0 || cropPosX - diff > imgWidth) {
                    return;
                  } else if (cropPosY - diff < 0 || cropPosY - diff > imgHeight) {
                    return;
                  } else if (cropSize + diff < 50) {
                    return;
                  } else if (cropSize + diff > min(imgWidth, imgHeight)) {
                    return;
                  }
                  cropSize = cropSize + diff;
                  cropPosX -= diff;
                  cropPosY -= diff;
                });
              },
              onScaleEnd: (details) {
                setState(() {
                  isReSizing = false;
                });
              },
              child: Container(
                width: vertexSize,
                height: vertexSize,
                color: Colors.transparent,
              ),
            ),
          ),

          /// Top Right Vertex
          Positioned(
            top: cropPosY,
            left: cropPosX + cropSize - vertexSize,
            child: GestureDetector(
              onScaleStart: (details) {
                setState(() {
                  isReSizing = true;
                  sizePosX = details.focalPoint.dx;
                  sizePosY = details.focalPoint.dy;
                });
              },
              onScaleUpdate: (details) {
                double updatePosX = details.focalPoint.dx;
                double updatePosY = details.focalPoint.dy;

                double diffX = sizePosX - updatePosX;
                double diffY = sizePosY - updatePosY;
                double diff = diffX.abs() > diffY.abs() ? diffX : diffY;

                double newCropPosY = (diffX >= 0 && diffY < 0) ? cropPosY + diff.abs() : cropPosY - diff.abs();
                double newCropSize = (diffX >= 0 && diffY < 0) ? cropSize - diff.abs() : cropSize + diff.abs();
                setState(() {
                  sizePosX = updatePosX;
                  sizePosY = updatePosY;
                  if (cropPosX + newCropSize < 0 || cropPosX + newCropSize > imgWidth) {
                    return;
                  } else if (newCropPosY < 0 || newCropPosY > imgHeight) {
                    return;
                  } else if (newCropSize < 50) {
                    return;
                  } else if (newCropSize > min(imgWidth, imgHeight)) {
                    return;
                  }
                  cropSize = newCropSize;
                  cropPosY = newCropPosY;
                });
              },
              onScaleEnd: (details) {
                setState(() {
                  isReSizing = false;
                });
              },
              child: Container(
                width: vertexSize,
                height: vertexSize,
                color: Colors.transparent,
              ),
            ),
          ),

          /// Bottom Left Vertex
          Positioned(
            top: cropPosY + cropSize - vertexSize,
            left: cropPosX,
            child: GestureDetector(
              onScaleStart: (details) {
                setState(() {
                  isReSizing = true;
                  sizePosX = details.focalPoint.dx;
                  sizePosY = details.focalPoint.dy;
                });
              },
              onScaleUpdate: (details) {
                double updatePosX = details.focalPoint.dx;
                double updatePosY = details.focalPoint.dy;

                double diffX = sizePosX - updatePosX;
                double diffY = sizePosY - updatePosY;
                double diff = diffX.abs() > diffY.abs() ? diffX.abs() : diffY.abs();

                /// diffX<0 && diffY>=0 = 사이즈 줄어들 때
                double newCropPosX = (diffX < 0 && diffY >= 0) ? cropPosX + diff : cropPosX - diff;
                double newCropSize = (diffX < 0 && diffY >= 0) ? cropSize - diff : cropSize + diff;

                setState(() {
                  sizePosX = updatePosX;
                  sizePosY = updatePosY;
                  if (cropPosY + newCropSize > imgHeight) {
                    return;
                  } else if (newCropPosX < 0 || newCropPosX + newCropSize > imgWidth) {
                    return;
                  } else if (newCropSize < 50) {
                    return;
                  } else if (newCropSize > min(imgWidth, imgHeight)) {
                    return;
                  }
                  cropSize = newCropSize;
                  cropPosX = newCropPosX;
                });
              },
              onScaleEnd: (details) {
                setState(() {
                  isReSizing = false;
                });
              },
              child: Container(
                width: vertexSize,
                height: vertexSize,
                color: Colors.transparent,
              ),
            ),
          ),

          /// Bottom Right Vertex
          if (!loading)
            Positioned(
              top: cropPosY + cropSize - vertexSize,
              left: cropPosX + cropSize - vertexSize,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onScaleStart: (details) {
                  setState(() {
                    isReSizing = true;
                    sizePosX = details.focalPoint.dx;
                    sizePosY = details.focalPoint.dy;
                  });
                },
                onScaleUpdate: (details) {
                  double updatePosX = details.focalPoint.dx;
                  double updatePosY = details.focalPoint.dy;

                  double diffX = sizePosX - updatePosX;
                  double diffY = sizePosY - updatePosY;
                  double diff = diffX.abs() > diffY.abs() ? diffX : diffY;

                  /// diff > 0 : size decrease
                  /// diff < 0 : size increase
                  double newCropSize = cropSize - diff;
                  setState(() {
                    sizePosX = updatePosX;
                    sizePosY = updatePosY;
                    if (cropPosX + newCropSize > imgWidth || cropPosY + newCropSize > imgHeight) {
                      return;
                    } else if (newCropSize < 50) {
                      return;
                    } else if (newCropSize > min(imgWidth, imgHeight)) {
                      return;
                    }
                    cropSize = newCropSize;
                  });
                },
                onScaleEnd: (details) {
                  setState(() {
                    isReSizing = false;
                  });
                },
                child: Container(
                  width: vertexSize,
                  height: vertexSize,
                  color: Colors.transparent,
                ),
              ),
            ),
          if (isReSizing)
            CustomPaint(
              painter: ImageCropGridPainter(
                gridW: cropSize,
                gridH: cropSize,
                posX: cropPosX,
                posY: cropPosY,
              ),
            ),
        ],
      ),
    );
  }
}