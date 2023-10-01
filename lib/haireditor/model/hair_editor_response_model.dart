import 'dart:convert';
import 'dart:io';

import 'package:json_annotation/json_annotation.dart';

part 'hair_editor_response_model.g.dart';

@JsonSerializable(converters: [CustomFileConverter()])
class HairEditorResponseModel {
  final File resultImg;

  HairEditorResponseModel({
    required this.resultImg,
});

  factory HairEditorResponseModel.fromJson(Map<String, dynamic> json)
  => _$HairEditorResponseModelFromJson(json);
}

class CustomFileConverter extends JsonConverter<File, String> {
  const CustomFileConverter();

  @override
  File fromJson(String json) {
    return File.fromRawPath(base64Decode(json));
    // throw UnimplementedError();
  }

  @override
  String toJson(File object) {
    return base64Encode(object.readAsBytesSync());
    // throw UnimplementedError();
  }
}