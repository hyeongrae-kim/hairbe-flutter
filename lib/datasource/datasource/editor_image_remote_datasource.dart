import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hairbe_front/core/network/dio.dart';
import 'package:hairbe_front/core/network/http_client_provider.dart';

final editorImageRemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final httpClient = ref.watch(httpClientProvider);
  final remoteDataSource = EditorImageRemoteDataSource._(dio, httpClient);

  return remoteDataSource;
});

class EditorImageRemoteDataSource {
  final Dio dio;
  final HttpClient httpClient;

  EditorImageRemoteDataSource._(this.dio, this.httpClient);

  Future<void> uploadImageToRemoteStorage(String url, File image) async {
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
      throw Exception("s3-save error");
    }
  }

  Future<Uint8List> downloadImageFromRemoteStorage(String url) async {
    HttpClientRequest request = await httpClient.getUrl(Uri.parse(url));
    HttpClientResponse response = await request.close();
    if(response.statusCode!=200){
      throw Exception("Exception when download image from remote url");
    }
    return await consolidateHttpClientResponseBytes(response);
  }
}
