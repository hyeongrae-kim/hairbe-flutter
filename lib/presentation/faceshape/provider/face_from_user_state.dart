import 'dart:io';

enum Gender { male, female }

enum Chin  { OVAL, ROUND, DIAMOND, SQUARE, TRIANGLE }

class FaceFromUser {
  File? originalImageFile;
  File? cheekImageFile;
  File? chinImageFile;
  Gender? gender;
  Chin? chin;
  bool? cheek;
  String? userName;

  FaceFromUser({
    this.originalImageFile,
    this.cheekImageFile,
    this.chinImageFile,
    this.gender,
    this.chin,
    this.cheek,
    this.userName,
  });

  FaceFromUser copyWith({
    File? originalImageFile,
    File? cheekImageFile,
    File? chinImageFile,
    Gender? gender,
    Chin? chin,
    bool? cheek,
    String? userName,
  }) {
    return FaceFromUser(
      originalImageFile: originalImageFile ?? this.originalImageFile,
      cheekImageFile: cheekImageFile ?? this.cheekImageFile,
      chinImageFile: chinImageFile ?? this.chinImageFile,
      gender: gender ?? this.gender,
      chin: chin ?? this.chin,
      cheek: cheek ?? this.cheek,
      userName: userName ?? this.userName,
    );
  }
}
