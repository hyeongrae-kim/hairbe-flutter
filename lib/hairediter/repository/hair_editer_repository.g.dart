// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hair_editer_repository.dart';

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers

class _HairEditerRepository implements HairEditerRepository {
  _HairEditerRepository(
    this._dio, {
    this.baseUrl,
  });

  final Dio _dio;

  String? baseUrl;

  @override
  Future<Model<HairEditerResponseModel?>> getCompositeBangImg({
    required originalImg,
    required cannyImg,
    required maskImg,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = FormData();
    _data.files.add(MapEntry(
      'originalImg',
      MultipartFile.fromFileSync(
        originalImg.path,
        filename: originalImg.path.split(Platform.pathSeparator).last,
        contentType: MediaType.parse('image/jpg'),
      ),
    ));
    _data.files.add(MapEntry(
      'cannyImg',
      MultipartFile.fromFileSync(
        cannyImg.path,
        filename: cannyImg.path.split(Platform.pathSeparator).last,
        contentType: MediaType.parse('image/jpg'),
      ),
    ));
    _data.files.add(MapEntry(
      'maskImg',
      MultipartFile.fromFileSync(
        maskImg.path,
        filename: maskImg.path.split(Platform.pathSeparator).last,
        contentType: MediaType.parse('image/jpg'),
      ),
    ));
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<HairEditerResponseModel>>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
      contentType: 'multipart/form-data',
    )
            .compose(
              _dio.options,
              '/api/v2/HairEditTool/bang',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<HairEditerResponseModel?>.fromJson(
      _result.data!,
      (json) => json == null
          ? null
          : HairEditerResponseModel.fromJson(json as Map<String, dynamic>),
    );
    return value;
  }

  RequestOptions _setStreamType<T>(RequestOptions requestOptions) {
    if (T != dynamic &&
        !(requestOptions.responseType == ResponseType.bytes ||
            requestOptions.responseType == ResponseType.stream)) {
      if (T == String) {
        requestOptions.responseType = ResponseType.plain;
      } else {
        requestOptions.responseType = ResponseType.json;
      }
    }
    return requestOptions;
  }
}
