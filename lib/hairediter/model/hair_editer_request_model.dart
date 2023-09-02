import 'dart:io';

class HairEditerRequestModel {
  final File originalImg;
  final File cannyImg;
  final File maskImg;

  const HairEditerRequestModel({
    required this.originalImg,
    required this.cannyImg,
    required this.maskImg,
  });

  HairEditerRequestModel copyWith({
    File? originalImg,
    File? cannyImg,
    File? maskImg,
  }) {
    return HairEditerRequestModel(
      originalImg: originalImg ?? this.originalImg,
      cannyImg: cannyImg ?? this.cannyImg,
      maskImg: maskImg ?? this.maskImg,
    );
  }
}
