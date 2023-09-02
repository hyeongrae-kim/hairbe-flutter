import 'dart:io';

import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/env/Env.dart';
import 'package:hairbe_front/hairediter/model/hair_editer_response_model.dart';
import 'package:retrofit/retrofit.dart';
import 'package:http_parser/http_parser.dart';

import '../../common/dio/dio.dart';
import '../../common/model/base_model.dart';

part 'hair_editer_repository.g.dart';

final hairEditerRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final repository = HairEditerRepository(dio, baseUrl: 'http://${Env.instance.getHost()}');

  return repository;
});

@RestApi()
abstract class HairEditerRepository {
  factory HairEditerRepository(Dio dio, {String baseUrl}) = _HairEditerRepository;

  @POST('/api/v2/HairEditTool/bang')
  @MultiPart()
  Future<Model<HairEditerResponseModel?>> getCompositeBangImg({
    @Part(contentType: "image/jpg") required File originalImg,
    @Part(contentType: "image/jpg") required File cannyImg,
    @Part(contentType: "image/jpg") required File maskImg,
  });
}
