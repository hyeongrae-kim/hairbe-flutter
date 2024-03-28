// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_analysis_remote_data_source.dart';

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers

class _FaceAnalysisRemoteDataSource implements FaceAnalysisRemoteDataSource {
  _FaceAnalysisRemoteDataSource(
    this._dio, {
    this.baseUrl,
  });

  final Dio _dio;

  String? baseUrl;

  @override
  Future<Model<ReportIdModel?>> requestPhotoId({
    required file,
    required username,
    required cheekbone,
    required jawShape,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = FormData();
    _data.files.add(MapEntry(
      'file',
      MultipartFile.fromFileSync(
        file.path,
        filename: file.path.split(Platform.pathSeparator).last,
        contentType: MediaType.parse('image/jpg'),
      ),
    ));
    _data.fields.add(MapEntry(
      'username',
      username,
    ));
    _data.fields.add(MapEntry(
      'cheekbone',
      cheekbone,
    ));
    _data.fields.add(MapEntry(
      'jawShape',
      jawShape,
    ));
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<ReportIdModel>>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
      contentType: 'multipart/form-data',
    )
            .compose(
              _dio.options,
              '/analysis',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<ReportIdModel?>.fromJson(
      _result.data!,
      (json) => json == null
          ? null
          : ReportIdModel.fromJson(json as Map<String, dynamic>),
    );
    return value;
  }

  @override
  Future<Model<AnalysisPhotoModel?>> getAnalysisPhoto(
      {required faceAnalysisId}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<AnalysisPhotoModel>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/analysis/${faceAnalysisId}',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<AnalysisPhotoModel?>.fromJson(
      _result.data!,
      (json) => json == null
          ? null
          : AnalysisPhotoModel.fromJson(json as Map<String, dynamic>),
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
