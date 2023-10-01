// import 'dart:io';
// import 'dart:ui';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:hairbe_front/common/layout/default_layout.dart';
// import 'package:hairbe_front/common/view/error_screen.dart';
// import 'package:hairbe_front/haireditor/component/scanner_widget.dart';
// import 'package:hairbe_front/haireditor/provider/hair_editor_provider.dart';
//
// import '../../common/const/colors.dart';
// import '../model/hair_editor_request_files_model.dart';
//
// class EditLoadingScreen extends ConsumerStatefulWidget {
//   const EditLoadingScreen({Key? key}) : super(key: key);
//
//   @override
//   ConsumerState<EditLoadingScreen> createState() => _EditLoadingScreenState();
// }
//
// class _EditLoadingScreenState extends ConsumerState<EditLoadingScreen> with WidgetsBindingObserver{
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     /// background에서 foreground로 전환시 이미지 생성 완료 여부 확인하기.
//     if(state==AppLifecycleState.resumed){
//       ///
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     HairEditorRequestFilesModel? hairEditorRequestModel = ref.read(hairEditorRequestFilesProvider);
//     String resultImgPath = ref.watch(hairEditorCompleteProvider);
//     print(resultImgPath);
//     if (hairEditorRequestModel == null) {
//       return const ErrorScreen(
//         errorText: '이미지 생성 중 에러가 발생하였습니다.',
//       );
//     }
//
//     final File bangImg = hairEditorRequestModel.cannyImg;
//     final screenW = MediaQuery.of(context).size.width;
//
//     return DefaultLayout(
//       backgroundColor: Colors.black,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             SizedBox(width: screenW, child: LoadingImageWidget(bangImg: bangImg)),
//             const SizedBox(height: 24.0),
//             const Text(
//               '이미지 생성 중이에요',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 17.0,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 24.0),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class LoadingImageWidget extends StatefulWidget {
//   final File bangImg;
//
//   const LoadingImageWidget({
//     required this.bangImg,
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   State<LoadingImageWidget> createState() => _LoadingImageWidgetState();
// }
//
// class _LoadingImageWidgetState extends State<LoadingImageWidget> with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//
//   // bool scanning = false;
//
//   void animateScanAnimation(bool reverse) {
//     if (reverse) {
//       _animationController.reverse(from: 1.0);
//     } else {
//       _animationController.forward(from: 0.0);
//     }
//   }
//
//   @override
//   void initState() {
//     _animationController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
//     _animationController.addStatusListener((status) {
//       if (status == AnimationStatus.completed) {
//         animateScanAnimation(true);
//       } else if (status == AnimationStatus.dismissed) {
//         animateScanAnimation(false);
//       }
//     });
//     _animationController.forward(from: 0.0);
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(16.0),
//       child: Stack(
//         children: [
//           SizedBox(
//             width: MediaQuery.of(context).size.width,
//             child: Image.file(widget.bangImg, fit: BoxFit.fitWidth),
//           ),
//           ScannerAnimation(false, MediaQuery.of(context).size.width, animation: _animationController),
//         ],
//       ),
//     );
//   }
// }
