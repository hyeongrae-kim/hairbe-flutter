import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:http_parser/http_parser.dart';
import 'package:dio/dio.dart' hide Headers;

import '../../common/dio/dio.dart';

part 'hair_editor_s3_remote_data_source.g.dart';

final hairEditorS3RemoteDataSourceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final remoteDataSource = HairEditorS3RemoteDataSource(dio);

  return remoteDataSource;
});

@RestApi()
abstract class HairEditorS3RemoteDataSource {
  factory HairEditorS3RemoteDataSource(Dio dio) = _HairEditorS3RemoteDataSource;

  @PUT('{s3Url}')
  @MultiPart()
  Future<HttpResponse<dynamic>> putImgToS3({
    @Path() required String s3Url,
    @Part(contentType: "image/png") required File file,
  });
}
