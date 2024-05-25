// import 'dart:io';
// import 'dart:math';
//
// import 'package:flutter/material.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
// import 'package:hairbe_front/common/layout/default_layout.dart';
// import 'package:hairbe_front/haireditor/component/face_points_paint.dart';
// import 'package:image_picker/image_picker.dart';
//
// class FaceTest extends StatefulWidget {
//
//   const FaceTest({Key? key}) : super(key: key);
//
//   @override
//   State<FaceTest> createState() => _FaceTestState();
// }
//
// class _FaceTestState extends State<FaceTest> {
//   XFile? img;
//   late double imgWidth;
//   late double imgHeight;
//   late double imgRatio;
//   List<Point<int>?> points = [];
//   bool hasImg = false;
//
//   @override
//   Widget build(BuildContext context) {
//     final screenW = MediaQuery.of(context).size.width;
//     final ImagePicker picker = ImagePicker();
//     final options = FaceDetectorOptions(
//       enableLandmarks: true,
//       enableContours: true,
//       performanceMode: FaceDetectorMode.accurate,
//     );
//     final faceDetector = FaceDetector(options: options);
//
//     return DefaultLayout(
//       appbar: AppBar(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           if(hasImg)
//             Stack(
//               children: [
//                 Image.file(File(img!.path), fit: BoxFit.fitWidth, width: screenW,),
//                 facePointsPaint(points),
//               ],
//             ),
//           const SizedBox(width: 10.0),
//           ElevatedButton(
//             onPressed: () async {
//               final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//               if(image==null){
//                 return;
//               }
//               var decodedImage = await decodeImageFromList(File(image.path).readAsBytesSync());
//
//               setState(() {
//                 img = image;
//                 imgWidth = decodedImage.width.toDouble();
//                 imgHeight = decodedImage.height.toDouble();
//                 imgRatio = screenW/imgWidth;
//               });
//
//               List<Face> faces = await faceDetector.processImage(InputImage.fromFilePath(image.path));
//
//               // print(faces.length);
//               List<Point<int>?> tmp = [];
//               for (final face in faces) {
//                 for(final type in FaceContourType.values){
//                   // print(face.contours[type]);
//                   if(face.contours[type]==null){
//                     continue;
//                   }
//                   List<Point<int>?> faceContourType = face.contours[type]!.points;
//                   int i=0;
//                   for(i; i<faceContourType.length; i++){
//                     if(faceContourType[i]==null){
//                       tmp.add(null);
//                     } else{
//                       tmp.add(Point((faceContourType[i]!.x*imgRatio).toInt(), (faceContourType[i]!.y*imgRatio).toInt()));
//                     }
//                   }
//                 }
//               }
//
//               setState(() {
//                 points = tmp;
//                 hasImg = true;
//               });
//             },
//             child: Text('앨범'),
//           ),
//         ],
//       ),
//     );
//   }
// }
