import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class ImageCropScreen extends StatefulWidget {
  final File imgFile;
  final double imgWidth;
  final double imgHeight;

  const ImageCropScreen({
    required this.imgFile,
    required this.imgWidth,
    required this.imgHeight,
    Key? key,
  }) : super(key: key);

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  double cropPosX = 0;
  double cropPosY = 0;
  double cropSize = 100;

  late double dragPosX;
  late double dragPosY;
  late double sizePosX;
  late double sizePosY;

  bool isReSizing = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double screenH = MediaQuery.of(context).size.height;
    const double vertexSize = 15.0;

    double imageWidth = screenW - 48; // padding 24 * 2
    double imageRatio = imageWidth / widget.imgWidth;
    double imageHeight = widget.imgHeight * imageRatio;

    return DefaultLayout(
      backgroundColor: Colors.black,
      child: SafeArea(
        bottom: true,
        top: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40.0),
            const Text(
              '1:1 비율로\n사진을 잘라주세요!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.0,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
            Expanded(
              child: Center(
                child: SizedBox(
                  width: imageWidth,
                  height: imageHeight,
                  child: Stack(
                    children: [
                      Image.file(
                        widget.imgFile,
                        fit: BoxFit.fitWidth,
                      ),
                      CustomPaint(
                        painter: ImageCropPainter(
                          imageW: imageWidth,
                          imageH: imageHeight,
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
                              } else if (cropPosX > imageWidth - cropSize) {
                                cropPosX = imageWidth - cropSize;
                              }
                              cropPosY += updatePos.dy - dragPosY;
                              if (cropPosY < 0) {
                                cropPosY = 0;
                              } else if (cropPosY > imageHeight - cropSize) {
                                cropPosY = imageHeight - cropSize;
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
                            double diff =
                                diffX.abs() > diffY.abs() ? diffX : diffY;

                            setState(() {
                              sizePosX = updatePosX;
                              sizePosY = updatePosY;
                              if (cropPosX - diff < 0 ||
                                  cropPosX - diff > imageWidth) {
                                return;
                              } else if (cropPosY - diff < 0 ||
                                  cropPosY - diff > imageHeight) {
                                return;
                              } else if (cropSize + diff < 50) {
                                return;
                              } else if (cropSize + diff >
                                  min(imageWidth, imageHeight)) {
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
                            double diff =
                                diffX.abs() > diffY.abs() ? diffX : diffY;

                            double newCropPosY = (diffX >= 0 && diffY < 0)
                                ? cropPosY + diff.abs()
                                : cropPosY - diff.abs();
                            double newCropSize = (diffX >= 0 && diffY < 0)
                                ? cropSize - diff.abs()
                                : cropSize + diff.abs();
                            setState(() {
                              sizePosX = updatePosX;
                              sizePosY = updatePosY;
                              if (cropPosX + newCropSize < 0 ||
                                  cropPosX + newCropSize > imageWidth) {
                                return;
                              } else if (newCropPosY < 0 ||
                                  newCropPosY > imageHeight) {
                                return;
                              } else if (newCropSize < 50) {
                                return;
                              } else if (newCropSize >
                                  min(imageWidth, imageHeight)) {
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
                            double diff = diffX.abs() > diffY.abs()
                                ? diffX.abs()
                                : diffY.abs();

                            /// diffX<0 && diffY>=0 = 사이즈 줄어들 때
                            double newCropPosX = (diffX < 0 && diffY >= 0)
                                ? cropPosX + diff
                                : cropPosX - diff;
                            double newCropSize = (diffX < 0 && diffY >= 0)
                                ? cropSize - diff
                                : cropSize + diff;

                            setState(() {
                              sizePosX = updatePosX;
                              sizePosY = updatePosY;
                              if (cropPosY + newCropSize > imageHeight) {
                                return;
                              } else if (newCropPosX < 0 ||
                                  newCropPosX + newCropSize > imageWidth) {
                                return;
                              } else if (newCropSize < 50) {
                                return;
                              } else if (newCropSize >
                                  min(imageWidth, imageHeight)) {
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
                      Positioned(
                        top: cropPosY + cropSize - vertexSize,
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
                            double diff =
                                diffX.abs() > diffY.abs() ? diffX : diffY;

                            /// diff > 0 : size decrease
                            /// diff < 0 : size increase
                            double newCropSize = cropSize - diff;
                            setState(() {
                              sizePosX = updatePosX;
                              sizePosY = updatePosY;
                              if (cropPosX + newCropSize > imageWidth ||
                                  cropPosY + newCropSize > imageHeight) {
                                return;
                              } else if (newCropSize < 50) {
                                return;
                              } else if (newCropSize >
                                  min(imageWidth, imageHeight)) {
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
                ),
              ),
            ),
            const SizedBox(height: 24.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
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
                    onPressed: () {},
                    icon: const Icon(
                      Icons.check_rounded,
                      size: 24.0,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5.0),
          ],
        ),
      ),
    );
  }
}

class ImageCropGridPainter extends CustomPainter {
  final double gridW;
  final double gridH;
  final double posX;
  final double posY;

  ImageCropGridPainter({
    required this.gridW,
    required this.gridH,
    required this.posX,
    required this.posY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint gridLine = Paint()
      ..strokeWidth = 0.5
      ..color = Colors.white;

    canvas.drawLine(Offset(posX + (gridW / 3), posY),
        Offset(posX + (gridW / 3), posY + gridH), gridLine);
    canvas.drawLine(Offset(posX + gridW / 3 * 2, posY),
        Offset(posX + gridW / 3 * 2, posY + gridH), gridLine);
    canvas.drawLine(Offset(posX, posY + gridH / 3),
        Offset(posX + gridW, posY + gridH / 3), gridLine);
    canvas.drawLine(Offset(posX, posY + gridH / 3 * 2),
        Offset(posX + gridW, posY + gridH / 3 * 2), gridLine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

/// Crop Area 표시하는 Painter
class ImageCropPainter extends CustomPainter {
  final double imageW;
  final double imageH;
  final double gridW;
  final double gridH;
  final double posX;
  final double posY;

  ImageCropPainter({
    required this.imageW,
    required this.imageH,
    required this.gridW,
    required this.gridH,
    required this.posX,
    required this.posY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    List<double> xs = [0, 0, posX + gridW, 0];
    List<double> ys = [0, posY, posY, posY + gridH];
    List<double> ws = [imageW, posX, imageW - (posX + gridW), imageW];
    List<double> hs = [posY, gridH, gridH, imageH - (posY + gridH)];

    double vertexSize = 15.0;
    double vertexWidth = 4.0;

    /// background 불투명도 부분 paint
    Paint background = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.7);
    // ..isAntiAlias = true

    /// crop 영역 흰 라인 paint
    Paint cropAreaLine = Paint()
      ..strokeWidth = 1.0
      ..color = Colors.white;

    /// crop 영역 꼭짓점 paint
    Paint cropAreaVertex = Paint()
      ..strokeWidth = vertexWidth
      ..color = PRIMARY_BLUE;

    /// crop 영역이 아닌 부분 불투명도 처리
    Rect rect1 = Rect.fromLTWH(xs[0], ys[0], ws[0], hs[0]);
    Rect rect2 = Rect.fromLTWH(xs[1], ys[1], ws[1], hs[1]);
    Rect rect3 = Rect.fromLTWH(xs[2], ys[2], ws[2], hs[2]);
    Rect rect4 = Rect.fromLTWH(xs[3], ys[3], ws[3], hs[3]);
    canvas.drawRect(rect1, background);
    canvas.drawRect(rect2, background);
    canvas.drawRect(rect3, background);
    canvas.drawRect(rect4, background);

    /// crop 영역 흰색 라인 그리기
    canvas.drawLine(
        Offset(posX, posY), Offset(posX + gridW, posY), cropAreaLine);
    canvas.drawLine(Offset(posX + gridW, posY),
        Offset(posX + gridW, posY + gridH), cropAreaLine);
    canvas.drawLine(Offset(posX, posY + gridH),
        Offset(posX + gridW, posY + gridH), cropAreaLine);
    canvas.drawLine(
        Offset(posX, posY), Offset(posX, posY + gridH), cropAreaLine);

    /// crop 영역 모서리 칠하기
    /// topLeft
    canvas.drawLine(
        Offset(posX, posY), Offset(posX + vertexSize, posY), cropAreaVertex);
    canvas.drawLine(Offset(posX, posY - vertexWidth / 2),
        Offset(posX, posY + vertexSize), cropAreaVertex);

    /// topRight
    canvas.drawLine(Offset(posX + gridW - vertexSize, posY),
        Offset(posX + gridW, posY), cropAreaVertex);
    canvas.drawLine(Offset(posX + gridW, posY - vertexWidth / 2),
        Offset(posX + gridW, posY + vertexSize), cropAreaVertex);

    /// bottomRight
    canvas.drawLine(Offset(posX + gridW, posY + gridH - vertexSize),
        Offset(posX + gridW, posY + gridH + vertexWidth / 2), cropAreaVertex);
    canvas.drawLine(Offset(posX + gridW - vertexSize, posY + gridH),
        Offset(posX + gridW, posY + gridH), cropAreaVertex);

    /// bottomLeft
    canvas.drawLine(Offset(posX, posY + gridH - vertexSize),
        Offset(posX, posY + gridH + vertexWidth / 2), cropAreaVertex);
    canvas.drawLine(Offset(posX, posY + gridH),
        Offset(posX + vertexSize, posY + gridH), cropAreaVertex);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
