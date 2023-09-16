import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

Future<List<List<img.Point>>> getEyePoints(Uint8List cropImgRawData) async {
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

  return eyes;
}