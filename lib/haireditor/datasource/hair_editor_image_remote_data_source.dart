import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:hairbe_front/common/provider/http_client_provider.dart';

import '../../common/dio/dio.dart';

final hairEditorImageRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final httpClient = ref.watch(httpClientProvider);
  final remoteDataSource = HairEditorImageRemoteDataSource._(dio, httpClient);

  return remoteDataSource;
});

class HairEditorImageRemoteDataSource {
  final Dio dio;
  final HttpClient httpClient;

  HairEditorImageRemoteDataSource._(this.dio, this.httpClient);

  Future<bool> uploadImageToS3(String url, File image) async {
    Response uploadResMask = await dio.put(
      url,
      data: image.readAsBytesSync(),
      options: Options(
        contentType: "image/png",
        headers: {
          "Content-Length": image.readAsBytesSync().length,
        },
      ),
    );

    int? code = uploadResMask.statusCode;
    if(code==null || code!=200){
      return false;
    }
    return true;
  }

  Future<Uint8List?> downloadImageFromS3(String url) async {
    HttpClientRequest request = await httpClient.getUrl(Uri.parse(url));
    HttpClientResponse response = await request.close();
    if(response.statusCode!=200){
      return null;
    }
    return await consolidateHttpClientResponseBytes(response);
  }
}