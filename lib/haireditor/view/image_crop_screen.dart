import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class ImageCropScreen extends StatefulWidget {
  const ImageCropScreen({Key? key}) : super(key: key);

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  /// Todo: 앨범, 카메라에서 가져온 사진 width, height 가져오기. 그리고 initState에서 imageWidth, Height, Ratio설정

  final originWidth = 2316;
  final originHeight = 3088;

  double selectPosX = 0;
  double selectPosY = 0;

  late double dragPosX;
  late double dragPosY;

  @override
  void initState() {
    super.initState();
  }

  List<Widget> renderOpacityArea(double imageW, double imageH, double gridW,
      double gridH, double posX, double posY) {
    List<double> xs = [0, 0, posX + gridW, 0];
    List<double> ys = [0, posY, posY, 0];
    List<double> ws = [imageW, posX, imageW - (posX + gridW), imageW];
    List<double> hs = [posY, gridH, gridH, imageH - (posY + gridH)];

    List<Widget> opacityAreas = [];

    for (int i = 0; i < 4; i + 1) {
      opacityAreas.add(
        Positioned(
          left: xs[i],
          top: ys[i],
          child: Container(
            color: Colors.black.withOpacity(0.5),
            width: ws[i],
            height: hs[i],
          ),
        ),
      );
    }

    return opacityAreas;
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double screenH = MediaQuery.of(context).size.height;

    double imageWidth = screenW;
    double imageRatio = imageWidth / originWidth;
    double imageHeight = originHeight * imageRatio;

    return DefaultLayout(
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
      child: Center(
        child: SizedBox(
          width: imageWidth,
          height: imageHeight,
          child: Stack(
            children: [
              Image.asset(
                'asset/img/bang_edit_sample.jpeg',
                fit: BoxFit.fitWidth,
              ),
              ...renderOpacityArea(imageWidth, imageHeight, 100, 100, selectPosX, selectPosX),
              Positioned(
                top: selectPosY,
                left: selectPosX,
                child: GestureDetector(
                  onScaleStart: (details) {
                    setState(() {
                      dragPosX = details.focalPoint.dx;
                      dragPosY = details.focalPoint.dy;
                    });
                  },
                  onScaleUpdate: (details) {
                    Offset updatePos = details.focalPoint;

                    setState(() {
                      selectPosX += updatePos.dx - dragPosX;
                      if (selectPosX < 0) {
                        selectPosX = 0;
                      } else if (selectPosX > imageWidth - 100) {
                        /// 100=Container width
                        selectPosX = imageWidth - 100;
                      }
                      selectPosY += updatePos.dy - dragPosY;
                      if (selectPosY < 0) {
                        selectPosY = 0;
                      } else if (selectPosY > imageHeight - 100) {
                        /// 100=Container height
                        selectPosY = imageHeight - 100;
                      }

                      dragPosX = updatePos.dx;
                      dragPosY = updatePos.dy;
                    });
                  },
                  child: Container(
                    width: 100,
                    height: 100,
                    color: Colors.red.withOpacity(0.5),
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
