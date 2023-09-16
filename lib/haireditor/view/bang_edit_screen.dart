import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_request_files_model.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_result_path_provider.dart';
import 'package:hairbe_front/haireditor/utills/convert_ai_images.dart';
import 'package:hairbe_front/haireditor/utills/get_eye_points.dart';
import 'package:hairbe_front/haireditor/view/edit_result_screen.dart';
import 'package:hairbe_front/haireditor/view/test_screen.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../common/const/ai_img_values.dart';
import '../utills/calculate_img_size.dart';

class BangEditScreen extends ConsumerStatefulWidget {
  final Uint8List cropImgRawData;
  final double userImageRatio;

  const BangEditScreen({
    required this.cropImgRawData,
    required this.userImageRatio,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<BangEditScreen> createState() => _BangEditScreenState();
}

class _BangEditScreenState extends ConsumerState<BangEditScreen> with TickerProviderStateMixin {
  // final TransformationController _transformationController = TransformationController();
  List<List<img.Point>>? eyes;

  /// Bang Type Select Row
  final List<String> bangType = ['ALL', '풀뱅', '소프트 풀뱅', '시스루뱅', '처피뱅', '사이드뱅', '이너뱅', '히피뱅'];

  /// Bang Card Information for 중간평가
  final List<String> bangCardName = ['풀뱅 #1', '풀뱅 #2', '소프트풀뱅 #1', '소프트풀뱅 #2', '시스루뱅 #1'];
  final List<Color> bangCardColor = [Color(0xFFC89D9D), Color(0xFFC89D9D), Color(0xFFB2D1DD), Color(0xFFB2D1DD), Color(0xFFE4BAC5)];

  /// Bang Type, Image keys
  final List<GlobalKey> typeGlobalKeys = List<GlobalKey>.generate(8, (index) => GlobalKey());
  final List<GlobalKey> bangsGlobalKeys = List<GlobalKey>.generate(5, (index) => GlobalKey());

  /// Bang Image Edit 조작 변수
  Offset bangImgPosition = Offset.zero;
  late double bangImgOriginWidth;
  late double bangImgOriginHeight;
  late double bangImgWidth;
  late double bangImgHeight;
  late double bangImgRatio;
  Offset bangImgCenter = Offset.zero;
  late Offset bangImgPastOffset;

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      setEyes();
    });
  }

  setEyes() async {
    final tmp = await getEyePoints(widget.cropImgRawData);
    setState(() {
      eyes = tmp;
    });
    print('complete set eyes val');
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    final topSpace = AppBar().preferredSize.height + MediaQuery.of(context).padding.top + 10.0; // 10.0 -> Container size top of image

    const double horizontalPad = 16.0;

    // var radius = sqrt(pow(bangImgPosition.dy + 12 - bangImgCenter.dy, 2) + pow(bangImgPosition.dx + 12 - bangImgCenter.dx, 2));
    // var initialAngle = atan2(bangImgPosition.dy + 12 - bangImgCenter.dy, bangImgPosition.dx + 12 - bangImgCenter.dx);
    // var space = 10;
    //
    // var leftTopPosY = radius * sin(bangImgAngle + initialAngle) + bangImgCenter.dy;
    // var leftTopPosX = radius * cos(bangImgAngle + initialAngle) + bangImgCenter.dx;
    // var bottomRightPosY = radius*sin(bangImgAngle+initialAngle+pi) + bangImgCenter.dy+space;
    // var bottomRightPosX = radius*cos(bangImgAngle+initialAngle+pi) + bangImgCenter.dx+space;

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
        left: false,
        right: false,
        child: Column(
          children: [
            const SizedBox(height: 10.0),
            renderMainImage(screenW, topSpace),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 15.0),

                    /// Bang Type Select 영역
                    SizedBox(
                      height: 35.0,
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
                    const SizedBox(height: 15.0),

                    /// Bang Image Card List
                    SizedBox(
                      height: 120.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () async {
                              Scrollable.ensureVisible(bangsGlobalKeys[index].currentContext!,
                                  alignment: 0.5, duration: const Duration(milliseconds: 350));

                              Size size = await getAssetImgSize('asset/img/bang_sample${index + 1}.png');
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
                            if (selectedImage == null || isLoading || eyes == null) {
                              return;
                            }
                            setState(() {
                              isLoading = true;
                            });

                            final ByteData data = await rootBundle.load(selectedImage!);
                            img.Image? bangImageMemory = img.decodeImage(data.buffer.asUint8List());
                            img.Image? userImageMemory = img.decodeImage(widget.cropImgRawData);
                            if (bangImageMemory == null || userImageMemory == null) {
                              /// Todo: error 처리하기. Dialog 띄우기
                              return;
                            }

                            /// AI 이미지 생성위한 이미지 3장 제작
                            Uint8List originalImgRawData;
                            Uint8List cannyImgRawData;
                            Uint8List maskImgRawData;
                            (originalImgRawData, cannyImgRawData, maskImgRawData) = await convertAiImages(
                              bangImageMemory: bangImageMemory,
                              userImageMemory: userImageMemory,
                              originUserImgWidth: IMG_RESIZE_SIZE,
                              originUserImgHeight: IMG_RESIZE_SIZE,
                              screenW: screenW,
                              bangImgAngle: bangImgAngle,
                              bangImgWidth: bangImgWidth,
                              bangImgHeight: bangImgHeight,
                              bangImgOriginWidth: bangImgOriginWidth,
                              bangImgOriginHeight: bangImgOriginHeight,
                              bangImgPosition: bangImgPosition,
                              eyes: eyes!,
                            );

                            try {
                              /// 파일 저장소 불러오기, 경로 및 파일이름 제작.
                              final tempDir = await getTemporaryDirectory();
                              final SharedPreferences prefs = await SharedPreferences.getInstance();

                              String imgPath = '${tempDir.path}/EditorImages';
                              String now = DateTime.now().year.toString() + DateTime.now().month.toString() + DateTime.now().day.toString();
                              String imgName = '${const Uuid().v4()}_$now';

                              /// AI 이미지 생성을 위한 임시파일 생성
                              if (Directory(imgPath).existsSync()) {
                                await Directory(imgPath).delete(recursive: true);
                              }
                              await Directory(imgPath).create();
                              File originalImgFile = await File('$imgPath/${imgName}_originImg.png').create();
                              await originalImgFile.writeAsBytes(originalImgRawData, flush: true);
                              File cannyImgFile = await File('$imgPath/${imgName}_cannyImg.png').create();
                              await cannyImgFile.writeAsBytes(cannyImgRawData, flush: true);
                              File maskImgFile = await File('$imgPath/${imgName}_maskImg.png').create();
                              await maskImgFile.writeAsBytes(maskImgRawData, flush: true);

                              /// 서버 전송 전 데이터 준비
                              ref.read(hairEditorIdProvider.notifier).update((state) => imgName);
                              ref.read(hairEditorRequestFilesProvider.notifier).update(
                                    (state) => HairEditorRequestFilesModel(
                                      originalImg: originalImgFile,
                                      cannyImg: cannyImgFile,
                                      maskImg: maskImgFile,
                                    ),
                                  );
                              // 아래의 값을 ResultPage가 읽고 로딩을 띄우므로 Result 가기 전 점검
                              ref.read(hairEditorResultPathProvider.notifier).update((state) => NO_PATH);

                              /// 서버 전송
                              await ref.read(hairEditorProvider.notifier).getResultImg();
                              final resp = ref.read(hairEditorProvider);
                              if (resp is! Model<int?>) {
                                /// Todo error 처리
                                return;
                              } else if (resp.data == null) {
                                /// Todo error 처리
                                return;
                              }
                              int waitRank = resp.data == null ? 0 : resp.data!;

                              /// 서버 응답 저장
                              await prefs.setString('image_name', imgName);
                              await prefs.setInt('wait_rank', waitRank);
                              await prefs.setString('start_time', DateTime.now().toString());
                              await prefs.setBool('image_updated', false);

                              setState(() {
                                isLoading = false;
                              });

                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return EditResultScreen(
                                        beforeImg: cannyImgFile,
                                      );
                                    },
                                  ),
                                );
                              }
                            } catch (e) {
                              /// Todo error 처리
                              print(e);
                            }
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
    );
  }

  Widget renderMainImage(double screenW, double topSpace) {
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
            Image.memory(widget.cropImgRawData),
            if (selectedImage != null) bangImgWidget(selectedImage!, bangImgWidth, bangImgHeight, topSpace),
          ],
        ),
      ),
    );
  }

  Widget bangImgWidget(String selectImage, double imgWidth, double imgHeight, double topSpace) {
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
