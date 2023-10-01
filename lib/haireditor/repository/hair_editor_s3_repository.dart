import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:http_parser/http_parser.dart';
import 'package:dio/dio.dart' hide Headers;

import '../../common/dio/dio.dart';

part 'hair_editor_s3_repository.g.dart';

final hairEditorS3RepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final repository = HairEditorS3Repository(dio);

  return repository;
});

@RestApi()
abstract class HairEditorS3Repository {
  factory HairEditorS3Repository(Dio dio) = _HairEditorS3Repository;

  @PUT('{s3Url}')
  @MultiPart()
  Future<HttpResponse<dynamic>> putImgToS3({
    @Path() required String s3Url,
    @Part(contentType: "image/png") required File file,
  });
}
