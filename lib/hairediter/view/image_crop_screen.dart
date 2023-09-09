import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hairbe_front/common/const/ai_img_values.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/hairediter/view/bang_edit_screen.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class ImageCropScreen extends StatefulWidget {
  final File imgFile;

  const ImageCropScreen({
    required this.imgFile,
    Key? key,
  }) : super(key: key);

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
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
  bool initLoading = true;

  String? errorState;

  @override
  void initState() {
    super.initState();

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
      errorState = '사진 선택에 문제가 생겼어요.\n다시 진행해 주세요.';
      return;
    }
    if (key2.currentContext != null) {
      final RenderBox renderBox = key2.currentContext!.findRenderObject() as RenderBox;
      size2 = renderBox.size;
    } else {
      errorState = '사진 선택에 문제가 생겼어요.\n다시 진행해 주세요.';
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
      initLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double screenH = MediaQuery.of(context).size.height;

    return DefaultLayout(
      backgroundColor: Colors.black,
      child: SafeArea(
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
            if (initLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
            if (!initLoading) renderImg(screenW),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              key: key2,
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
                  onPressed: () async {
                    // final stopwatch = Stopwatch()..start();
                    img.Image? cropImg = img.decodeImage(widget.imgFile.readAsBytesSync());
                    if (cropImg == null) {
                      /// Todo img error 처리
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

                    /// Mlkit 적용위해 임시 파일 생성
                    final tempDir = await getTemporaryDirectory();
                    File tmpFile = await File('${tempDir.path}/cropTempImg.png').create();
                    await tmpFile.writeAsBytes(cropImgRawData, flush: true);

                    /// Mlkit 활용하여 사용자 눈 좌표 찍기
                    final options = FaceDetectorOptions(
                      enableLandmarks: true,
                      enableContours: true,
                      performanceMode: FaceDetectorMode.accurate,
                    );
                    final faceDetector = FaceDetector(options: options);
                    List<Face> faces = await faceDetector.processImage(
                      InputImage.fromFile(tmpFile),
                    );

                    List<List<img.Point>> eyes = [];
                    double factor = 0.3; // 20% increase
                    for(final face in faces){
                      List<img.Point> left = [];
                      List<img.Point> right = [];
                      final leftEyePoints = face.contours[FaceContourType.leftEye]?.points;
                      final rightEyePoints = face.contours[FaceContourType.rightEye]?.points;
                      if(leftEyePoints!=null){
                        for(final leftEye in leftEyePoints){
                          left.add(img.Point(leftEye.x, leftEye.y));
                        }
                        Point<double> midpoint = Point<double>(
                          left.map((point) => point.x).reduce((a, b) => a + b) / left.length,
                          left.map((point) => point.y).reduce((a, b) => a + b) / left.length,
                        );

                        double maxDist = 0;
                        for(final l in left){
                          if((l.x-midpoint.x).abs()>maxDist){
                            maxDist = (l.x-midpoint.x).abs();
                          } else if((l.y-midpoint.y).abs()>maxDist){
                            maxDist = (l.y-midpoint.y).abs();
                          }
                        }

                        left = left.map((originalPoint) {
                          double dx = originalPoint.x - midpoint.x;
                          double dy = originalPoint.y - midpoint.y;

                          double newX = midpoint.x + dx + (dx<0 ? maxDist*factor*(-1) : maxDist*factor);
                          double newY = midpoint.y + dy + (dy<0 ? maxDist*factor*(-1) : maxDist*factor);
                          return img.Point(newX, newY);
                        }).toList();
                        eyes.add(left);
                      }
                      if(rightEyePoints!=null){
                        for(final rightEye in rightEyePoints){
                          right.add(img.Point(rightEye.x, rightEye.y));
                        }
                        Point<double> midpoint = Point<double>(
                          right.map((point) => point.x).reduce((a, b) => a + b) / left.length,
                          right.map((point) => point.y).reduce((a, b) => a + b) / left.length,
                        );

                        double maxDist = 0;
                        for(final r in right){
                          if((r.x-midpoint.x).abs()>maxDist){
                            maxDist = (r.x-midpoint.x).abs();
                          } else if((r.y-midpoint.y).abs()>maxDist){
                            maxDist = (r.y-midpoint.y).abs();
                          }
                        }

                        right = right.map((originalPoint) {
                          double dx = originalPoint.x - midpoint.x;
                          double dy = originalPoint.y - midpoint.y;
                          double newX = midpoint.x + dx + (dx<0 ? maxDist*factor*(-1) : maxDist*factor);
                          double newY = midpoint.y + dy + (dy<0 ? maxDist*factor*(-1) : maxDist*factor);
                          return img.Point(newX, newY);
                        }).toList();
                        eyes.add(right);
                      }
                      eyes.add(left);
                      eyes.add(right);
                    }
                    /// 좌표 받아왔으므로 임시 파일 제거
                    tmpFile.delete();

                    // print('Image Crop Time ${stopwatch.elapsed}');
                    if (context.mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return BangEditScreen(
                              cropImgRawData: cropImgRawData,
                              userImageRatio: imgRatio,
                              points: eyes,
                            );
                          },
                        ),
                      );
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
          if (!initLoading)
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

    canvas.drawLine(Offset(posX + (gridW / 3), posY), Offset(posX + (gridW / 3), posY + gridH), gridLine);
    canvas.drawLine(Offset(posX + gridW / 3 * 2, posY), Offset(posX + gridW / 3 * 2, posY + gridH), gridLine);
    canvas.drawLine(Offset(posX, posY + gridH / 3), Offset(posX + gridW, posY + gridH / 3), gridLine);
    canvas.drawLine(Offset(posX, posY + gridH / 3 * 2), Offset(posX + gridW, posY + gridH / 3 * 2), gridLine);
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
    canvas.drawLine(Offset(posX, posY), Offset(posX + gridW, posY), cropAreaLine);
    canvas.drawLine(Offset(posX + gridW, posY), Offset(posX + gridW, posY + gridH), cropAreaLine);
    canvas.drawLine(Offset(posX, posY + gridH), Offset(posX + gridW, posY + gridH), cropAreaLine);
    canvas.drawLine(Offset(posX, posY), Offset(posX, posY + gridH), cropAreaLine);

    /// crop 영역 모서리 칠하기
    /// topLeft
    canvas.drawLine(Offset(posX, posY), Offset(posX + vertexSize, posY), cropAreaVertex);
    canvas.drawLine(Offset(posX, posY - vertexWidth / 2), Offset(posX, posY + vertexSize), cropAreaVertex);

    /// topRight
    canvas.drawLine(Offset(posX + gridW - vertexSize, posY), Offset(posX + gridW, posY), cropAreaVertex);
    canvas.drawLine(Offset(posX + gridW, posY - vertexWidth / 2), Offset(posX + gridW, posY + vertexSize), cropAreaVertex);

    /// bottomRight
    canvas.drawLine(Offset(posX + gridW, posY + gridH - vertexSize), Offset(posX + gridW, posY + gridH + vertexWidth / 2), cropAreaVertex);
    canvas.drawLine(Offset(posX + gridW - vertexSize, posY + gridH), Offset(posX + gridW, posY + gridH), cropAreaVertex);

    /// bottomLeft
    canvas.drawLine(Offset(posX, posY + gridH - vertexSize), Offset(posX, posY + gridH + vertexWidth / 2), cropAreaVertex);
    canvas.drawLine(Offset(posX, posY + gridH), Offset(posX + vertexSize, posY + gridH), cropAreaVertex);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
