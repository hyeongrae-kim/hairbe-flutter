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
import 'package:hairbe_front/haireditor/model/hair_editor_images_model.dart';
import 'package:hairbe_front/haireditor/model/image_edit_model.dart';
import 'package:hairbe_front/haireditor/provider/crop_image_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_id_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_parts_provider.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
import 'package:hairbe_front/haireditor/provider/image_edit_provider.dart';
import 'package:hairbe_front/haireditor/utills/get_eye_points.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../common/const/default_values.dart';
import '../../env/Env.dart';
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

class BangEditScreen extends ConsumerStatefulWidget {
  const BangEditScreen({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<BangEditScreen> createState() => _BangEditScreenState();
}

class _BangEditScreenState extends ConsumerState<BangEditScreen> with TickerProviderStateMixin {
  List<List<img.Point>>? eyes;
  final List<String> bangType = ['ALL', Intl.message('bangTypeFull'), Intl.message('bangTypeSeeThrough'), Intl.message('bangTypeSide')];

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

  /// 선택된 img file path
  String? bangImgPath;

  /// 선택중인 bang type idx
  int selectTypeIdx = 0;

  /// 선택중인 bang img idx
  int selectImgIdx = -1;

  /// bang img를 선택해서 size, rotate를 편집중인 상태
  bool toggleBangImg = false;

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
    ref.read(hairEditorPartsProvider.notifier).getHairParts('BANG');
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
    final appDirPath = ref.watch(appDirPathProvider);
    final prefs = ref.watch(prefProvider);
    final cropImgRawData = ref.read(cropImageProvider);

    if (prefs == null || appDirPath == null || cropImgRawData == null) {
      return ErrorScreen(errorText: Intl.message('storageRightsDesc'));
    }

    if (parts is Model<List<HairEditorImagesModel>?>) {
      if (Env.instance.getType() == BuildType.prod && !logging) {
        logScreenView('HairEditorLoadingCompleteScreen');
        setState(() {
          logging = true;
        });
      }
    }

    /// set Bang Type, Image keys for animation
    List<GlobalKey> typeGlobalKeys;
    List<GlobalKey> bangsGlobalKeys;
    if (parts is Model<List<HairEditorImagesModel>?>) {
      typeGlobalKeys = List<GlobalKey>.generate(parts.data!.length, (index) => GlobalKey());
      bangsGlobalKeys = List<GlobalKey>.generate(parts.data!.length, (index) => GlobalKey());
    } else {
      typeGlobalKeys = List<GlobalKey>.generate(8, (index) => GlobalKey());
      bangsGlobalKeys = List<GlobalKey>.generate(8, (index) => GlobalKey());
    }

    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    final topSpace = AppBar().preferredSize.height + MediaQuery.of(context).padding.top + 10.0; // 10.0 -> Container size top of image
    const double horizontalPad = 16.0;

    /// iphone se 사이즈에서 높이가 맞지않음. 이를 해결하기 위해 imgViewSize 재조정
    double imgViewSize = screenW;
    if (273 > screenH - topSpace - screenW) {
      imgViewSize = screenH - topSpace - 273;
    }

    if (parts is ModelError) {
      return ErrorScreen(errorText: parts.message);
    }

    List<String> thumbnailImgPaths = [];
    List<String> partImgPaths = [];
    if (parts is Model<List<HairEditorImagesModel>?>) {
      List<String>? imgNames = prefs.getStringList('BANG_imgNames');
      if (imgNames == null) {
        return ErrorScreen(errorText: Intl.message('storageRightsDesc'));
      }
      for (final name in imgNames) {
        /// choppy 제외
        if (!name.contains('choppy')) {
          thumbnailImgPaths.add('$appDirPath/BANG/thumbnail/$name');
          partImgPaths.add('$appDirPath/BANG/parts/$name');
        }
      }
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
                  const SizedBox(height: 10.0),
                  renderMainImage(imgViewSize, topSpace, cropImgRawData),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: horizontalPad),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                          const SizedBox(height: 15.0),

                          /// Bang Image Card List
                          SizedBox(
                            height: 120.0,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (BuildContext context, int index) {
                                if (thumbnailImgPaths.isEmpty || partImgPaths.isEmpty) {
                                  return const SkeletonWidget(width: 90.0, height: 120.0, radius: 4.0);
                                }
                                if (parts is ModelLoading) {
                                  return const SkeletonWidget(width: 90.0, height: 120.0, radius: 4.0);
                                } else if (parts is ModelError) {
                                  return const SkeletonWidget(width: 90.0, height: 120.0, radius: 4.0);
                                }
                                parts as Model<List<HairEditorImagesModel>?>;
                                // final resp = parts.data!;
                                // String imgName = resp[index].name;
                                // String category = resp[index].stickerCategory;
                                if (selectTypeIdx == 1 && !thumbnailImgPaths[index].contains('full')) {
                                  return Container();
                                } else if (selectTypeIdx == 2 && !thumbnailImgPaths[index].contains('see_through')) {
                                  return Container();
                                } else if (selectTypeIdx == 3 && !thumbnailImgPaths[index].contains('side')) {
                                  return Container();
                                }

                                return GestureDetector(
                                  onTap: () async {
                                    if (isLoading) {
                                      return;
                                    }
                                    Scrollable.ensureVisible(bangsGlobalKeys[index].currentContext!,
                                        alignment: 0.5, duration: const Duration(milliseconds: 350));

                                    File partImgFile = File(partImgPaths[index]);
                                    Uint8List partImgBytes = await partImgFile.readAsBytes();
                                    img.Image? partImg = img.decodeImage(partImgBytes);
                                    if (partImg == null) {
                                      if (context.mounted) showErrorDialog(context, Intl.message('errorMsgImageLoading'));
                                      return;
                                    }

                                    double originBangImgWidth = partImg.width.toDouble();
                                    double originBangImgHeight = partImg.height.toDouble();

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
                                      bangImgPath = partImgPaths[index];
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
                              if (bangImgPath == null || isLoading || eyes == null) {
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
                                    bangImgPath: bangImgPath!,
                                    imgViewSize: imgViewSize,
                                    imgOriginWidth: originUserImgWidth,
                                    hairImgAngle: bangImgAngle,
                                    hairImgWidth: bangImgWidth,
                                    hairImgHeight: bangImgHeight,
                                    hairImgOriginWidth: bangImgOriginWidth,
                                    hairImgOriginHeight: bangImgOriginHeight,
                                    hairImgPositionDx: bangImgPosition.dx,
                                    hairImgPositionDy: bangImgPosition.dy,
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
                                color: bangImgPath != null ? null : MID_GREY,
                                gradient: bangImgPath != null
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
            if (thumbnailImgPaths.isEmpty)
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
          toggleBangImg = false;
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
            if (bangImgPath != null) bangImgWidget(bangImgPath!, bangImgWidth, bangImgHeight, topSpace),
          ],
        ),
      ),
    );
  }

  Widget bangImgWidget(String selectImage, double imgWidth, double imgHeight, double topSpace) {
    /// margin size -> position에 영향미침
    /// border -> bang image size에 영향미침
    const editButtonSize = 30.0;
    const editIconSize = 20.0;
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
                child: Image.file(
                  File(bangImgPath!),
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
                        bangImgPath = null;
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
