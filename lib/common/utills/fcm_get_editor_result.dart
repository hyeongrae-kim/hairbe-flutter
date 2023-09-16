import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> getEditorResult(String imgUrl) async {
  /// Download image from S3 URL
  HttpClient httpClient = HttpClient();
  HttpClientRequest request = await httpClient.getUrl(Uri.parse(imgUrl));
  HttpClientResponse response = await request.close();
  Uint8List bytes = await consolidateHttpClientResponseBytes(response);

  /// Save image to User Directory
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final Directory dir = await getApplicationDocumentsDirectory();
  String path = '${dir.path}/ResultImages';
  if(!Directory(path).existsSync()){
    await Directory(path).create();
  }
  if(File('$path/resultImg.png').existsSync()){
    File('$path/resultImg.png').delete();
  }
  File file = await File('$path/resultImg.png').create();
  await file.writeAsBytes(bytes);
  await prefs.setBool('image_updated', true);
}