// import 'dart:async';
// import 'dart:io';
// import 'dart:typed_data';
//
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:hairbe_front/common/component/error_dialog.dart';
// import 'package:hairbe_front/common/component/permission_dialog.dart';
// import 'package:hairbe_front/common/layout/default_layout.dart';
// import 'package:hairbe_front/common/storages/storages.dart';
// import 'package:hairbe_front/common/utills/ga_log_event.dart';
// import 'package:hairbe_front/haireditor/component/circle_button.dart';
// import 'package:hairbe_front/haireditor/component/save_complete_dialog.dart';
// import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
// import 'package:hairbe_front/haireditor/provider/hair_editor_wait_rank_provider.dart';
// import 'package:hairbe_front/haireditor/provider/image_process_text_provider.dart';
// import 'package:hairbe_front/haireditor/repository/hair_editor_repository_impl.dart';
// import 'package:hairbe_front/haireditor/utills/editor_prefs_clear.dart';
// import 'package:image_gallery_saver/image_gallery_saver.dart';
// import 'package:intl/intl.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:share_plus/share_plus.dart';
//
// import '../../common/const/colors.dart';
// import '../../common/const/default_values.dart';
// import '../provider/hair_editor_state_provider.dart';
//
// class EditResultScreen extends ConsumerWidget {
//   static String get routeName => '/edit_result';
//
//   final String? beforeImgPath;
//
//   const EditResultScreen({
//     this.beforeImgPath,
//     Key? key,
//   }) : super(key: key);
//
//   final bool showDialog = false;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final Size size = MediaQuery.sizeOf(context);
//     final double screenW = size.width;
//     final double screenH = size.height;
//     final EdgeInsets padding = MediaQuery.paddingOf(context);
//     final double spaces = padding.vertical + AppBar().preferredSize.height;
//     final double bottomH = screenH - (screenW + spaces);
//
//     final String appDirPath = ref.read(appDirProvider).requireValue.path;
//     final String resultImgPath = '$appDirPath/ResultImages/resultImg.png';
//
//     final waitRank = ref.read(hairEditorWaitRankProvider);
//     final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);
//
//     if(hairEditorState==HairEditorState.complete){
//       editorPrefsClear();
//     }
//
//     return PopScope(
//       canPop: hairEditorState == HairEditorState.loading ? false : true,
//       onPopInvoked: (didPop){
//         if(hairEditorState != HairEditorState.loading){
//           ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
//         }
//       },
//       child: DefaultLayout(
//         backgroundColor: Colors.white,
//         appbar: _appbar(context, ref),
//         child: SafeArea(
//           top: true,
//           bottom: true,
//           child: Column(
//             children: [
//               Stack(
//                 children: [
//                   if (beforeImgPath != null)
//                     _ResultImage(
//                       beforeImgPath: beforeImgPath!,
//                     ),
//                   if (beforeImgPath == null)
//                     SizedBox(
//                       width: screenW,
//                       child: Image.file(
//                         File(resultImgPath),
//                         fit: BoxFit.fitWidth,
//                       ),
//                     ),
//                   if (waitRank != null && hairEditorState != HairEditorState.complete) const _CustomLoadingIndicator(),
//                 ],
//               ),
//               SizedBox(
//                 height: bottomH,
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: hairEditorState == HairEditorState.complete
//                       ? [
//                           const _Buttons(),
//                         ]
//                       : [],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   AppBar _appbar(BuildContext context, WidgetRef ref) {
//     return AppBar(
//       backgroundColor: Colors.white,
//       foregroundColor: Colors.black,
//       elevation: 0,
//       centerTitle: false,
//       leading: IconButton(
//         onPressed: () {
//           HairEditorState state = ref.read(hairEditorStateProvider);
//           final length = GoRouter.of(context).routerDelegate.currentConfiguration.matches.length;
//           if (state == HairEditorState.loading) {
//             for (var i = length; i > 0; i--) {
//               String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
//               if (routeName != '/editor') {
//                 context.pop();
//               } else {
//                 break;
//               }
//             }
//           } else {
//             ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
//             editorPrefsClear();
//             for (var i = length; i > 0; i--) {
//               String? routeName = GoRouter.of(context).routerDelegate.currentConfiguration.matches[i - 1].matchedLocation;
//               if (routeName != '/hair_editor' && routeName != '/' && GoRouter.of(context).canPop()) {
//                 context.pop();
//               } else {
//                 break;
//               }
//             }
//           }
//         },
//         icon: Icon(
//           ref.read(hairEditorStateProvider) == HairEditorState.loading ? Icons.home_rounded : Icons.arrow_back_ios_outlined,
//           color: Colors.black,
//           size: 24.0,
//         ),
//       ),
//     );
//   }
// }
//
// class _CustomLoadingIndicator extends ConsumerStatefulWidget {
//   const _CustomLoadingIndicator({Key? key}) : super(key: key);
//
//   @override
//   ConsumerState<_CustomLoadingIndicator> createState() => _CustomLoadingIndicatorState();
// }
//
// class _CustomLoadingIndicatorState extends ConsumerState<_CustomLoadingIndicator> {
//   Timer? _timer;
//   int percentage = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     setPercentage();
//   }
//
//   @override
//   void dispose() {
//     if (_timer != null) {
//       _timer?.cancel();
//     }
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final double screenW = MediaQuery.of(context).size.width;
//     final HairEditorState hairEditorState = ref.watch(hairEditorStateProvider);
//     final String processText = ref.watch(imageProcessTextProvider);
//
//     if (hairEditorState == HairEditorState.complete) {
//       setState(() {
//         percentage = 100;
//       });
//     }
//
//     return AnimatedOpacity(
//       opacity: hairEditorState == HairEditorState.loading ? 1.0 : 0.0,
//       duration: const Duration(milliseconds: 500),
//       child: Container(
//         width: screenW,
//         height: screenW,
//         color: Colors.black.withOpacity(0.5),
//         child: Stack(
//           children: [
//             Center(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   SizedBox(
//                     width: 100,
//                     height: 100,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                       value: percentage / 100,
//                       strokeWidth: 10,
//                     ),
//                   ),
//                   const SizedBox(height: 15.0),
//                   Text(
//                     processText,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 15.0,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Center(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     '${percentage.toString()}%',
//                     style: const TextStyle(
//                       fontSize: 17.0,
//                       fontWeight: FontWeight.w700,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 15.0),
//                   const Text(
//                     '',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 15.0,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void setPercentage() async {
//     int? waitRank = ref.read(hairEditorWaitRankProvider);
//     if (waitRank == null) {
//       return;
//     }
//
//     final int time = (waitRank+1)*EDITOR_TIME;
//     final intervalTime = time * 1000 / 100;
//
//     if (percentage != 100) {
//       _timer = Timer.periodic(
//         Duration(milliseconds: intervalTime.toInt()),
//         (timer) {
//           setState(() {
//             if (ref.read(hairEditorStateProvider) == HairEditorState.complete) {
//               percentage = 100;
//             } else {
//               if (percentage < 100) {
//                 if (percentage == 99 && ref.read(hairEditorStateProvider) != HairEditorState.complete) {
//                   return;
//                 } else {
//                   percentage += 1;
//                 }
//               }
//             }
//           });
//         },
//       );
//     }
//   }
// }
//
// class _ResultImage extends ConsumerStatefulWidget {
//   final String beforeImgPath;
//
//   const _ResultImage({
//     required this.beforeImgPath,
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   ConsumerState<_ResultImage> createState() => _ResultImageState();
// }
//
// class _ResultImageState extends ConsumerState<_ResultImage> with WidgetsBindingObserver {
//   bool showDialog = false;
//
//   @override
//   void initState() {
//     super.initState();
//     logScreenView('EditorResultLoadingScreen');
//     WidgetsBinding.instance.addObserver(this);
//     setImageExpirationTimer();
//   }
//
//   /// 완료받아서 들어올 시 검사안함
//   Future<void> setImageExpirationTimer() async {
//     int? waitRank = ref.read(hairEditorWaitRankProvider);
//     if (waitRank == null) return;
//     await Future.delayed(Duration(seconds: (waitRank + 1) * EDITOR_TIME * 2)).then((value) async {
//       if(mounted){
//         bool? updated = ref.read(hairEditorRepositoryImplProvider).getEditorImageUpdate();
//         if (updated == null || updated == true) {
//           return;
//         } else {
//           await checkForGeneratedImage();
//         }
//       } else {
//         return;
//       }
//     });
//   }
//
//   Future<void> checkForGeneratedImage() async {
//     try{
//       await ref.read(hairEditorProvider.notifier).checkEditorState();
//     } catch(e) {
//       if (context.mounted) showErrorDialog(context, Intl.message('errorMsgImageServer'));
//     }
//   }
//
//   @override
//   void dispose() {
//     super.dispose();
//     WidgetsBinding.instance.removeObserver(this);
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     super.didChangeAppLifecycleState(state);
//     if (state == AppLifecycleState.resumed) {
//       if (ref.read(hairEditorStateProvider) != HairEditorState.complete) {
//         checkForGeneratedImage();
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final screenW = MediaQuery.sizeOf(context).width;
//     final hairEditorState = ref.watch(hairEditorStateProvider);
//     final appDirPath = ref.read(appDirProvider).requireValue.path;
//     final resultImgPath = '$appDirPath/ResultImages/resultImg.png';
//
//     if (hairEditorState == HairEditorState.complete) {
//       GACustomEvents.logScreenView('EditorGetResultScreen');
//       editorPrefsClear();
//     }
//
//     return Stack(
//       children: [
//         renderBeforeImage(screenW, widget.beforeImgPath),
//         AnimatedOpacity(
//           opacity: hairEditorState != HairEditorState.complete ? 0.0 : 1.0,
//           duration: const Duration(milliseconds: 1500),
//           child: hairEditorState != HairEditorState.complete
//               ? Container(
//                   color: Colors.transparent,
//                 )
//               : SizedBox(
//                   width: screenW,
//                   child: Image.file(
//                     File(resultImgPath),
//                     fit: BoxFit.fitWidth,
//                   ),
//                 ),
//         ),
//       ],
//     );
//   }
//
//   Widget renderBeforeImage(double screenW, String beforeImgPath) {
//     if (!File(beforeImgPath).existsSync()) {
//       return Container(
//         width: screenW,
//         height: screenW,
//         color: LIGHT_GREY,
//         child: Center(
//           child: Text(
//             Intl.message('errorMsgStorage'),
//             style: const TextStyle(
//               fontSize: 17.0,
//               fontWeight: FontWeight.w400,
//               color: Colors.black,
//             ),
//           ),
//         ),
//       );
//     } else {
//       return SizedBox(
//         width: screenW,
//         child: Image.file(
//           File(beforeImgPath),
//           fit: BoxFit.fitWidth,
//         ),
//       );
//     }
//   }
// }
//
// class _Buttons extends ConsumerStatefulWidget {
//   const _Buttons({
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   ConsumerState<_Buttons> createState() => _ButtonsState();
// }
//
// class _ButtonsState extends ConsumerState<_Buttons> {
//   bool clickSave = false;
//
//   @override
//   Widget build(BuildContext context) {
//     final double screenW = MediaQuery.of(context).size.width;
//     final double screenH = MediaQuery.of(context).size.height;
//     final bool showTabletMode = screenW / screenH >= 0.6 ? true : false;
//     final double footerHeight = screenH-(screenW + AppBar().preferredSize.height + MediaQuery.of(context).padding.top + MediaQuery.of(context).padding.bottom);
//
//     final double buttonSize = showTabletMode ? footerHeight / 2.5 : screenW / 3.5;
//     final double iconSize = buttonSize / 2.5;
//
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         GestureDetector(
//           onTap: () {
//             String appDirPath = ref.read(appDirProvider).requireValue.path;
//             logButtonClick('AIImageShareButton');
//             XFile file = XFile('$appDirPath/ResultImages/resultImg.png');
//             Share.shareXFiles([file]);
//           },
//           child: CircleButton(
//             buttonSize: buttonSize,
//             buttonColor: LIGHT_GREY,
//             iconSize: iconSize,
//             iconColor: Colors.black,
//             icon: Icons.link_rounded,
//             buttonName: Intl.message('shareButton'),
//             buttonNameColor: Colors.black,
//           ),
//         ),
//         GestureDetector(
//           onTap: () async {
//             if (clickSave) {
//               return;
//             }
//             setState(() {
//               clickSave = true;
//             });
//             logButtonClick('AIImageSaveButton');
//             String appDirPath = ref.read(appDirProvider).requireValue.path;
//
//             if (Platform.isAndroid) {
//               DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//               AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
//               int androidVersion = int.parse(androidInfo.version.release);
//
//               if (androidVersion < 13) {
//                 /// 안드로이드 버전이 티라미슈 미만일 때 (<13)
//                 var checkStatus = await Permission.storage.status;
//                 if (checkStatus.isDenied) {
//                   await [Permission.storage].request();
//                   bool isStorageAccepted = await Permission.storage.isGranted;
//                   if (isStorageAccepted) {
//                     savePhoto(appDirPath);
//                   } else {
//                     if (context.mounted) showPermissionDialog(context, Intl.message('photoSaveAccessRightsDesc'));
//                   }
//                 } else if (checkStatus.isPermanentlyDenied) {
//                   if (context.mounted) showPermissionDialog(context, Intl.message('photoSaveAccessRightsDesc'));
//                 } else {
//                   savePhoto(appDirPath);
//                 }
//               } else {
//                 /// 안드로이드 버전이 티라미슈 이상일 때 (>=13)
//                 savePhoto(appDirPath);
//               }
//             } else {
//               /// IOS
//               savePhoto(appDirPath);
//             }
//             setState(() {
//               clickSave = false;
//             });
//           },
//           child: CircleButton(
//             buttonSize: buttonSize,
//             buttonColor: PRIMARY_BLUE,
//             iconSize: iconSize,
//             iconColor: Colors.white,
//             icon: Icons.save_alt_rounded,
//             buttonName: Intl.message('saveButton'),
//             buttonNameColor: Colors.black,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Future<void> savePhoto(String appDirPath) async {
//     Uint8List imageBytes = File('$appDirPath/ResultImages/resultImg.png').readAsBytesSync();
//     final result = await ImageGallerySaver.saveImage(imageBytes, quality: 100);
//     if (context.mounted) showSaveCompleteDialog(context, result['isSuccess']);
//   }
// }
