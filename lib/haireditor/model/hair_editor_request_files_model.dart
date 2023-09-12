import 'dart:io';

class HairEditorRequestFilesModel {
  final File originalImg;
  final File cannyImg;
  final File maskImg;

  const HairEditorRequestFilesModel({
    required this.originalImg,
    required this.cannyImg,
    required this.maskImg,
  });

  HairEditorRequestFilesModel copyWith({
    File? originalImg,
    File? cannyImg,
    File? maskImg,
  }) {
    return HairEditorRequestFilesModel(
      originalImg: originalImg ?? this.originalImg,
      cannyImg: cannyImg ?? this.cannyImg,
      maskImg: maskImg ?? this.maskImg,
    );
  }
}
