import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/default_appbar.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/component/skeleton_widget.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/haireditor/model/image_edit_model.dart';
import 'package:hairbe_front/haireditor/provider/crop_image_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_parts_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_edit_provider.dart';
import 'package:hairbe_front/haireditor/utills/get_eye_points.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';

import '../../common/const/default_values.dart';
import '../provider/hair_editor_state_provider.dart';
import '../provider/image_process_text_provider.dart';

// var radius = sqrt(pow(bangImgPosition.dy + 12 - bangImgCenter.dy, 2) + pow(bangImgPosition.dx + 12 - bangImgCenter.dx, 2));
// var initialAngle = atan2(bangImgPosition.dy + 12 - bangImgCenter.dy, bangImgPosition.dx + 12 - bangImgCenter.dx);
// var space = 10;
//
// var leftTopPosY = radius * sin(bangImgAngle + initialAngle) + bangImgCenter.dy;
// var leftTopPosX = radius * cos(bangImgAngle + initialAngle) + bangImgCenter.dx;
// var bottomRightPosY = radius*sin(bangImgAngle+initialAngle+pi) + bangImgCenter.dy+space;
// var bottomRightPosX = radius*cos(bangImgAngle+initialAngle+pi) + bangImgCenter.dx+space;

class EditorScreen extends ConsumerStatefulWidget {
  static String get routeName => '/hair_editor';

  const EditorScreen({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<EditorScreen> createState() => _BangEditScreenState();
}

class _BangEditScreenState extends ConsumerState<EditorScreen> with TickerProviderStateMixin {
  List<List<img.Point>>? eyes;
  final List<String> bangType = ['ALL', Intl.message('bangTypeFull'), Intl.message('bangTypeSeeThrough'), Intl.message('bangTypeSide')];

  /// Parts Image Edit 조작 변수
  Offset partsImgPosition = Offset.zero;
  late double partsImgOriginWidth;
  late double partsImgOriginHeight;
  late double partsImgWidth;
  late double partsImgHeight;
  late double partsImgRatio;
  Offset partsImgCenter = Offset.zero;
  late Offset partsImgPastOffset;
  double partsImgAngle = 0;

  /// 선택된 img file path
  String? partsImgPath;

  /// 선택중인 parts type idx
  int selectTypeIdx = 0;

  /// 선택중인 parts img idx
  int selectImgIdx = -1;

  /// parts img를 선택해서 size, rotate를 편집중인 상태
  bool togglePartsImg = false;

  /// 로딩중
  bool isLoading = false;

  /// 로딩 로그 남겼는지 체크
  bool logging = false;

  /// 사진의 눈 위치를 찍어서 좌표 저장
  setEyes(Uint8List cropImgRawData) async {
    final tmp = await getEyePoints(cropImgRawData);
    setState(() {
      eyes = tmp;
    });
  }

  @override
  void initState() {
    super.initState();
    logScreenView('HairEditorScreen');

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final cropImgRawData = ref.read(cropImageProvider);
      if (cropImgRawData == null) {
        return;
      }
      setEyes(cropImgRawData);
    });
  }

  @override
  Widget build(BuildContext context) {
    final parts = ref.watch(hairEditorPartsProvider);
    final partsType = ref.watch(hairEditorPartTypeProvider);
    final appDirPath = ref.watch(appDirPathProvider);
    final cropImgRawData = ref.read(cropImageProvider);

    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    final topSpace = AppBar().preferredSize.height + MediaQuery.of(context).padding.top;
    const double horizontalPad = 16.0;

    /// 특정 기기들에서 높이가 맞지않음. 이를 해결하기 위해 imgViewSize 재조정
    double imgViewSize = screenW;
    final double bottomHeight = 264 + MediaQuery.of(context).padding.bottom;
    if (bottomHeight > screenH - topSpace - screenW) {
      imgViewSize = screenH - topSpace - bottomHeight;
    }

    /// set Bang Type, Image keys for animation
    List<GlobalKey> typeGlobalKeys;
    List<GlobalKey> partsGlobalKeys;

    /// Images Paths
    List<String> thumbnailImgPaths = [];
    List<String> partsImgPaths = [];

    if (appDirPath == null || cropImgRawData == null || partsType == null) {
      return ErrorScreen(errorText: Intl.message('storageRightsDesc'));
    }

    if (parts is ModelError) {
      return ErrorScreen(errorText: parts.message);
    } else if (parts is Model<List<String>?>) {
      if (parts.data == null) {
        return ErrorScreen(errorText: Intl.message('errorMsgServerDefault'));
      }
      if (!logging) {
        logScreenView('HairEditorLoadingCompleteScreen');
        setState(() {
          logging = true;
        });
      }

      final List<String> partsNames = parts.data!;
      typeGlobalKeys = List<GlobalKey>.generate(partsNames.length, (index) => GlobalKey());
      partsGlobalKeys = List<GlobalKey>.generate(partsNames.length, (index) => GlobalKey());

      if (partsType == BANG_EDITOR) {
        for (final name in partsNames) {
          if (!name.contains('choppy')) {
            /// choppy Bangs 제외
            thumbnailImgPaths.add('$appDirPath/$partsType/thumbnail/$name');
            partsImgPaths.add('$appDirPath/$partsType/parts/$name');
          }
        }
      } else {
        for (final name in partsNames) {
          thumbnailImgPaths.add('$appDirPath/$partsType/thumbnail/$name');
          partsImgPaths.add('$appDirPath/$partsType/parts/$name');
        }
      }
    } else {
      /// parts is ModelLoading
      typeGlobalKeys = List<GlobalKey>.generate(8, (index) => GlobalKey());
      partsGlobalKeys = List<GlobalKey>.generate(8, (index) => GlobalKey());
    }

    return WillPopScope(
      onWillPop: () async {
        // 이미지 처리 중 뒤로이동 방지
        if (isLoading) {
          return false;
        } else {
          return true;
        }
      },
      child: DefaultLayout(
        backgroundColor: Colors.white,
        child: Stack(
          children: [
            SafeArea(
              bottom: true,
              top: true,
              left: false,
              right: false,
              child: Column(
                children: [
                  defaultAppBar(
                    context: context,
                  ),
                  renderMainImage(imgViewSize, topSpace, cropImgRawData),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: horizontalPad),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 15.0),

                          /// Bang Type Select 영역
                          if (partsType == BANG_EDITOR)
                            SizedBox(
                              height: 35.0,
                              child: ListView.separated(
                                shrinkWrap: true,
                                scrollDirection: Axis.horizontal,
                                itemCount: bangType.length,
                                itemBuilder: (BuildContext context, int index) {
                                  return GestureDetector(
                                    onTap: () {
                                      if (isLoading) {
                                        return;
                                      }
                                      Scrollable.ensureVisible(typeGlobalKeys[index].currentContext!,
                                          alignment: 0.5, duration: const Duration(milliseconds: 350));
                                      setState(() {
                                        selectTypeIdx = index;
                                      });
                                    },
                                    child: Container(
                                      key: typeGlobalKeys[index],
                                      decoration: BoxDecoration(
                                        color: index == selectTypeIdx ? PRIMARY_BLUE : Colors.transparent,
                                        borderRadius: BorderRadius.circular(24.0),
                                      ),
                                      child: Center(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                                          child: Text(
                                            bangType[index],
                                            style: TextStyle(
                                              fontSize: 15.0,
                                              fontWeight: FontWeight.w500,
                                              color: index == selectTypeIdx ? Colors.white : DEEP_DARK_GREY,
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
                          if(partsType==BANG_EDITOR)
                            const SizedBox(height: 15.0),

                          /// Parts Image Card List
                          SizedBox(
                            height: 120.0,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (BuildContext context, int index) {
                                if (thumbnailImgPaths.isEmpty || partsImgPaths.isEmpty) {
                                  return const SkeletonWidget(width: 90.0, height: 120.0, radius: 4.0);
                                }
                                if (parts is ModelLoading) {
                                  return const SkeletonWidget(width: 90.0, height: 120.0, radius: 4.0);
                                } else if (parts is ModelError) {
                                  return const SkeletonWidget(width: 90.0, height: 120.0, radius: 4.0);
                                }
                                parts as Model<List<String>?>;
                                // final resp = parts.data!;
                                // String imgName = resp[index].name;
                                // String category = resp[index].stickerCategory;
                                if (selectTypeIdx == 1 && !thumbnailImgPaths[index].contains('full')) {
                                  return Container();
                                } else if (selectTypeIdx == 2 && !thumbnailImgPaths[index].contains('see_through')) {
                                  return Container();
                                } else if (selectTypeIdx == 3 && !thumbnailImgPaths[index].contains('side')) {
                                  return Container();
                                } else if (!File(thumbnailImgPaths[index]).existsSync()) {
                                  return Container();
                                }

                                return GestureDetector(
                                  onTap: () async {
                                    if (isLoading) {
                                      return;
                                    }
                                    Scrollable.ensureVisible(partsGlobalKeys[index].currentContext!,
                                        alignment: 0.5, duration: const Duration(milliseconds: 350));

                                    File partImgFile = File(partsImgPaths[index]);
                                    if (!partImgFile.existsSync()) {
                                      if (context.mounted) showErrorDialog(context, Intl.message('errorMsgImageLoading'));
                                      return;
                                    }
                                    Uint8List partImgBytes = await partImgFile.readAsBytes();
                                    img.Image? partImg = img.decodeImage(partImgBytes);
                                    if (partImg == null) {
                                      if (context.mounted) showErrorDialog(context, Intl.message('errorMsgImageLoading'));
                                      return;
                                    }

                                    double originBangImgWidth = partImg.width.toDouble();
                                    double originBangImgHeight = partImg.height.toDouble();

                                    setState(() {
                                      partsImgOriginWidth = originBangImgWidth;
                                      partsImgOriginHeight = originBangImgHeight;
                                      partsImgWidth = screenW / 3;
                                      partsImgRatio = (screenW / 3) / originBangImgWidth;
                                      partsImgHeight = originBangImgHeight * partsImgRatio;
                                      partsImgAngle = 0;
                                      if (originBangImgHeight * partsImgRatio > screenW) {
                                        partsImgHeight = screenW / 3;
                                        partsImgRatio = (screenW / 3) / originBangImgHeight;
                                        partsImgWidth = originBangImgWidth * partsImgRatio;
                                      }
                                      selectImgIdx = index;
                                      partsImgPath = partsImgPaths[index];
                                      partsImgPosition = Offset(screenW / 3, screenW / 3);
                                      togglePartsImg = true;
                                    });
                                  },
                                  child: Container(
                                    width: 90.0,
                                    height: 120.0,
                                    key: partsGlobalKeys[index],
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4.0),
                                    ),
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(4.0),
                                          child: Image.file(
                                            File(thumbnailImgPaths[index]),
                                            fit: BoxFit.fitHeight,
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
                                if (selectTypeIdx == 1 && !thumbnailImgPaths[index].contains('full')) {
                                  return Container();
                                } else if (selectTypeIdx == 2 && !thumbnailImgPaths[index].contains('see_through')) {
                                  return Container();
                                } else if (selectTypeIdx == 3 && !thumbnailImgPaths[index].contains('side')) {
                                  return Container();
                                }
                                return const SizedBox(width: 10.0);
                              },
                              itemCount: thumbnailImgPaths.isNotEmpty ? thumbnailImgPaths.length : 8,
                            ),
                          ),
                          const SizedBox(height: 5.0),
                          Expanded(child: Container()),
                          GestureDetector(
                            onTap: () async {
                              if (partsImgPath == null || isLoading || eyes == null) {
                                return;
                              }
                              setState(() {
                                isLoading = true;
                              });
                              logButtonClick('GeneratePhotoButton');
                              // final Stopwatch stopwatch = Stopwatch();

                              /// 이미지 압축
                              // print('이미지 압축 시작 ${stopwatch.elapsed}');
                              img.Image? originImg = img.decodeImage(cropImgRawData);
                              if (originImg == null) {
                                return;
                              }
                              final int originUserImgWidth = originImg.width;
                              final Uint8List userImgCompressData = await FlutterImageCompress.compressWithList(
                                cropImgRawData,
                                minHeight: IMG_RESIZE_SIZE,
                                minWidth: IMG_RESIZE_SIZE,
                                quality: 100,
                              );
                              // print('이미지 압축 종료 ${stopwatch.elapsed}');

                              ref.read(imageEditProvider.notifier).update((state) => ImageEditModel(
                                    userImgCompressData: userImgCompressData,
                                    bangImgPath: partsImgPath!,
                                    imgViewSize: imgViewSize,
                                    imgOriginWidth: originUserImgWidth,
                                    hairImgAngle: partsImgAngle,
                                    hairImgWidth: partsImgWidth,
                                    hairImgHeight: partsImgHeight,
                                    hairImgOriginWidth: partsImgOriginWidth,
                                    hairImgOriginHeight: partsImgOriginHeight,
                                    hairImgPositionDx: partsImgPosition.dx,
                                    hairImgPositionDy: partsImgPosition.dy,
                                    eyesList: eyes!,
                                  ));

                              await ref.read(hairEditorProvider.notifier).processImage();
                              if (ref.read(hairEditorProvider) is ModelError) {
                                setState(() {
                                  isLoading = false;
                                });
                                final resp = ref.read(hairEditorProvider);
                                resp as ModelError;
                                if (context.mounted) showErrorDialog(context, resp.message);
                              } else {
                                final String? tempDirPath = ref.read(tempDirPathProvider);
                                final String? imgId = ref.read(hairEditorIdProvider);
                                setState(() {
                                  isLoading = false;
                                });
                                if (tempDirPath == null || imgId == null) {
                                  if (context.mounted) showErrorDialog(context, Intl.message('errorMsgImageProcess'));
                                  return;
                                } else {
                                  /// Editor State 변경
                                  ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.loading);
                                  String beforeImgPath = '$tempDirPath/EditorImages/${imgId}_cannyImg.png';
                                  if (context.mounted) {
                                    ref.read(imageProcessTextProvider.notifier).update((state) => IMAGE_PROCESS_FIRST_TEXT);
                                    context.push(Uri(path: '/edit_result', queryParameters: {'before_img_path': beforeImgPath}).toString());
                                  }
                                }
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24.0),
                                color: partsImgPath != null ? null : MID_GREY,
                                gradient: partsImgPath != null
                                    ? const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF5BD9F6),
                                          Color(0xFFA39BFF),
                                          Color(0xFFF194ED),
                                        ],
                                      )
                                    : null,
                              ),
                              width: screenW,
                              height: 59.0,
                              child: Center(
                                child: Text(
                                  Intl.message('editorAIImageButton'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 17.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Row(
                          //   children: [
                          //     TextButton(
                          //       onPressed: () async {
                          //         if (isLoading) {
                          //           return;
                          //         }
                          //         logButtonClick('ChoosePhotoAgainButton');
                          //         try {
                          //           final ImagePicker picker = ImagePicker();
                          //           final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                          //           if (image != null) {
                          //             if (context.mounted) {
                          //               final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
                          //               for (var i = length; i > 0; i--) {
                          //                 if (GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation != '/editor') {
                          //                   context.pop();
                          //                 } else {
                          //                   break;
                          //                 }
                          //               }
                          //               context.push(Uri(path: '/image_crop', queryParameters: {
                          //                 'image_path': image.path,
                          //               }).toString());
                          //             }
                          //           }
                          //         } catch (e) {
                          //           showErrorDialog(context, '사진 선택 중\n에러가 발생했습니다.');
                          //         }
                          //       },
                          //       child: const Text(
                          //         '앨범',
                          //         style: TextStyle(
                          //           color: Colors.black,
                          //           fontSize: 17.0,
                          //           fontWeight: FontWeight.w400,
                          //         ),
                          //       ),
                          //     ),
                          //     Expanded(
                          //       child: Container(),
                          //     ),
                          //     TextButton(
                          //       onPressed: () async {
                          //         if (bangImgPath == null || isLoading || eyes == null) {
                          //           return;
                          //         }
                          //         setState(() {
                          //           isLoading = true;
                          //         });
                          //         logButtonClick('GeneratePhotoButton');
                          //         // final Stopwatch stopwatch = Stopwatch();
                          //
                          //         /// 이미지 압축
                          //         // print('이미지 압축 시작 ${stopwatch.elapsed}');
                          //         img.Image? originImg = img.decodeImage(cropImgRawData);
                          //         if (originImg == null) {
                          //           return;
                          //         }
                          //         final int originUserImgWidth = originImg.width;
                          //         final Uint8List userImgCompressData = await FlutterImageCompress.compressWithList(
                          //           cropImgRawData,
                          //           minHeight: IMG_RESIZE_SIZE,
                          //           minWidth: IMG_RESIZE_SIZE,
                          //           quality: 100,
                          //         );
                          //         // print('이미지 압축 종료 ${stopwatch.elapsed}');
                          //
                          //         ref.read(imageEditProvider.notifier).update((state) => ImageEditModel(
                          //               userImgCompressData: userImgCompressData,
                          //               bangImgPath: bangImgPath!,
                          //               imgViewSize: imgViewSize,
                          //               imgOriginWidth: originUserImgWidth,
                          //               hairImgAngle: bangImgAngle,
                          //               hairImgWidth: bangImgWidth,
                          //               hairImgHeight: bangImgHeight,
                          //               hairImgOriginWidth: bangImgOriginWidth,
                          //               hairImgOriginHeight: bangImgOriginHeight,
                          //               hairImgPositionDx: bangImgPosition.dx,
                          //               hairImgPositionDy: bangImgPosition.dy,
                          //               eyesList: eyes!,
                          //             ));
                          //
                          //         await ref.read(hairEditorProvider.notifier).processImage();
                          //         if (ref.read(hairEditorProvider) is ModelError) {
                          //           setState(() {
                          //             isLoading = false;
                          //           });
                          //           final resp = ref.read(hairEditorProvider);
                          //           resp as ModelError;
                          //           if (context.mounted) showErrorDialog(context, resp.message);
                          //         } else {
                          //           final String? tempDirPath = ref.read(tempDirPathProvider);
                          //           final String? imgId = ref.read(hairEditorIdProvider);
                          //           setState(() {
                          //             isLoading = false;
                          //           });
                          //           if (tempDirPath == null || imgId == null) {
                          //             if (context.mounted) showErrorDialog(context, '이미지 처리 중\n에러가 발생했습니다.');
                          //             return;
                          //           } else {
                          //             /// Editor State 변경
                          //             ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.loading);
                          //             String beforeImgPath = '$tempDirPath/EditorImages/${imgId}_cannyImg.png';
                          //             if (context.mounted) {
                          //               ref.read(imageProcessTextProvider.notifier).update((state) => IMAGE_PROCESS_FIRST_TEXT);
                          //               context.push(Uri(path: '/edit_result', queryParameters: {'before_img_path': beforeImgPath}).toString());
                          //             }
                          //           }
                          //         }
                          //       },
                          //       child: const Text(
                          //         '생성',
                          //         style: TextStyle(
                          //           color: Colors.black,
                          //           fontSize: 17.0,
                          //           fontWeight: FontWeight.w400,
                          //         ),
                          //       ),
                          //     ),
                          //   ],
                          // ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15.0),
                ],
              ),
            ),
            if (isLoading)
              Container(
                color: Colors.black.withOpacity(0.5),
                width: screenW,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      Intl.message('editorScreenLastLoading'),
                      style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    const CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            // if (thumbnailImgPaths.isEmpty)
            if (parts is ModelLoading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          Intl.message('editorScreenFirstLoading'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32.0),
                      const CircularProgressIndicator(
                        color: Colors.white,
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

  Widget renderMainImage(double imgViewSize, double topSpace, Uint8List cropImgRawData) {
    return GestureDetector(
      onTap: () {
        setState(() {
          togglePartsImg = false;
        });
      },
      child: SizedBox(
        width: imgViewSize,
        height: imgViewSize,
        child: Stack(
          children: [
            SizedBox(
              width: imgViewSize,
              child: Image.memory(
                cropImgRawData,
                fit: BoxFit.fitWidth,
              ),
            ),
            if (partsImgPath != null) partsImgWidget(partsImgPath!, partsImgWidth, partsImgHeight, topSpace),
          ],
        ),
      ),
    );
  }

  Widget partsImgWidget(String selectImage, double imgWidth, double imgHeight, double topSpace) {
    /// margin size -> position에 영향미침
    /// border -> bang image size에 영향미침
    const editButtonSize = 30.0;
    const editIconSize = 20.0;
    const elementMarginSize = editButtonSize / 2;
    // const elementPaddingSize = editIconSize / 6;
    // const miniSizeButtonSize = 8.0;
    const borderWidth = 2.0;

    return Positioned(
      left: partsImgPosition.dx,
      top: partsImgPosition.dy,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..rotateZ(partsImgAngle),
        child: GestureDetector(
          onTap: () {
            setState(() {
              togglePartsImg = true;
            });
          },
          onScaleStart: (details) {
            setState(() {
              if (!togglePartsImg) togglePartsImg = true;
              partsImgPastOffset = details.focalPoint;
              partsImgCenter =
                  Offset(partsImgPosition.dx + partsImgWidth / 2 + elementMarginSize, partsImgPosition.dy + partsImgHeight / 2 + elementMarginSize);
            });
          },
          onScaleUpdate: (details) {
            final dx = details.focalPoint.dx - partsImgPastOffset.dx;
            final dy = details.focalPoint.dy - partsImgPastOffset.dy;
            setState(() {
              if (!togglePartsImg) togglePartsImg = true;
              partsImgCenter = Offset(partsImgPosition.dx + dx + partsImgWidth / 2 + elementMarginSize,
                  partsImgPosition.dy + dy + partsImgHeight / 2 + elementMarginSize);
              partsImgPosition = Offset(partsImgPosition.dx + dx, partsImgPosition.dy + dy);
              partsImgPastOffset = details.focalPoint;
            });
          },
          child: Stack(
            children: [
              /// Hair Image
              Container(
                margin: const EdgeInsets.all(elementMarginSize),
                width: partsImgWidth,
                height: partsImgHeight,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: togglePartsImg ? Colors.white : Colors.transparent,
                    width: borderWidth,
                  ),
                ),
                child: Image.file(
                  File(partsImgPath!),
                  width: partsImgWidth,
                  height: partsImgHeight,
                  fit: BoxFit.fill,
                ),
              ),

              /// Close Button
              Positioned(
                left: 0,
                child: Offstage(
                  offstage: !togglePartsImg,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        partsImgPath = null;
                        selectImgIdx = -1;
                        togglePartsImg = false;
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
                  offstage: !togglePartsImg,
                  child: GestureDetector(
                    onPanStart: (details) {
                      setState(() {
                        partsImgCenter = Offset(partsImgPosition.dx + partsImgWidth / 2 + elementMarginSize,
                            partsImgPosition.dy + partsImgHeight / 2 + elementMarginSize);
                        partsImgPastOffset = Offset(details.globalPosition.dx, details.globalPosition.dy - topSpace);
                      });
                    },
                    onPanUpdate: (details) {
                      /// Resize
                      Offset bangImgNewOffset = Offset(details.globalPosition.dx, details.globalPosition.dy - topSpace);
                      double pastDist = (partsImgCenter - partsImgPastOffset).distance;
                      double newDist = (partsImgCenter - bangImgNewOffset).distance;

                      double newWidth = partsImgWidth * (newDist / pastDist);
                      double newHeight = partsImgHeight * (newDist / pastDist);

                      double newPositionX = partsImgPosition.dx - (newWidth - partsImgWidth) / 2;
                      double newPositionY = partsImgPosition.dy - (newHeight - partsImgHeight) / 2;

                      /// Rotate
                      // Calculate vectors relative to a
                      final vectorB = Offset(bangImgNewOffset.dx - partsImgCenter.dx, bangImgNewOffset.dy - partsImgCenter.dy);
                      final vectorC = Offset(partsImgPastOffset.dx - partsImgCenter.dx, partsImgPastOffset.dy - partsImgCenter.dy);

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
                        partsImgPosition = Offset(newPositionX, newPositionY);
                        partsImgWidth = newWidth;
                        partsImgHeight = newHeight;
                        partsImgPastOffset = bangImgNewOffset;
                        partsImgAngle -= newAngle;
                        partsImgCenter = Offset(newPositionX + newWidth / 2 + elementMarginSize, newPositionY + newHeight / 2 + elementMarginSize);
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
