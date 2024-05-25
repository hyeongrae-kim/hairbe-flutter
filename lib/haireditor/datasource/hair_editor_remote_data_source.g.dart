// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hair_editor_remote_data_source.dart';

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers

class _HairEditorRemoteDataSource implements HairEditorRemoteDataSource {
  _HairEditorRemoteDataSource(
    this._dio, {
    this.baseUrl,
  });

  final Dio _dio;

  String? baseUrl;

  @override
  Future<Model<List<HairEditorUploadUrlModel>?>> getImgUploadAuthorization({
    required imgName,
    required part,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'imgName': imgName,
      r'part': part,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<List<HairEditorUploadUrlModel>>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v1/HairEditTool/presignUploadUrls',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<List<HairEditorUploadUrlModel>>.fromJson(
      _result.data!,
      (json) => (json as List<dynamic>)
          .map<HairEditorUploadUrlModel>((i) =>
              HairEditorUploadUrlModel.fromJson(i as Map<String, dynamic>))
          .toList(),
    );
    return value;
  }

  @override
  Future<Model<HairEditorUploadUrlModel>> getSingleImgUploadAuthorization({
    required imgName,
    required part,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'imgName': imgName,
      r'part': part,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<HairEditorUploadUrlModel>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v1/HairEditTool/presignSingleUploadUrl',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<HairEditorUploadUrlModel>.fromJson(
      _result.data!,
      (json) => HairEditorUploadUrlModel.fromJson(json as Map<String, dynamic>),
    );
    return value;
  }

  @override
  Future<Model<String?>> getResultImg({
    required imgName,
    required part,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'imgName': imgName,
      r'part': part,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio
        .fetch<Map<String, dynamic>>(_setStreamType<Model<String>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v1/HairEditTool/presignDownloadUrl',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<String?>.fromJson(
      _result.data!,
      (json) => json as String?,
    );
    return value;
  }

  @override
  Future<Model<bool?>> getResultImgExist({
    required imgName,
    required part,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'imgName': imgName,
      r'part': part,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio
        .fetch<Map<String, dynamic>>(_setStreamType<Model<bool>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v1/HairEditTool/resultImgExist',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<bool?>.fromJson(
      _result.data!,
      (json) => json as bool?,
    );
    return value;
  }

  @override
  Future<Model<int?>> requestBangImgGeneration(
      {required hairEditorRequest}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(hairEditorRequest.toJson());
    final _result = await _dio
        .fetch<Map<String, dynamic>>(_setStreamType<Model<int>>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v2/HairEditTool/bang',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<int?>.fromJson(
      _result.data!,
      (json) => json as int?,
    );
    return value;
  }

  @override
  Future<Model<int?>> requestBaldImgGeneration(
      {required hairEditorRequest}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(hairEditorRequest.toJson());
    final _result = await _dio
        .fetch<Map<String, dynamic>>(_setStreamType<Model<int>>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v1/HairEditTool/bald',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<int?>.fromJson(
      _result.data!,
      (json) => json as int?,
    );
    return value;
  }

  @override
  Future<Model<int?>> requestFullHairImgGeneration(
      {required hairEditorRequest}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(hairEditorRequest.toJson());
    final _result = await _dio
        .fetch<Map<String, dynamic>>(_setStreamType<Model<int>>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v1/HairEditTool/full-hair',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<int?>.fromJson(
      _result.data!,
      (json) => json as int?,
    );
    return value;
  }

  @override
  Future<Model<List<HairEditorImagesModel>?>> getHairEditorImages({
    required part,
    required language,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'part': part,
      r'language': language,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<List<HairEditorImagesModel>>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v3/HairEditTool/getHairImgs',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<List<HairEditorImagesModel>>.fromJson(
      _result.data!,
      (json) => (json as List<dynamic>)
          .map<HairEditorImagesModel>(
              (i) => HairEditorImagesModel.fromJson(i as Map<String, dynamic>))
          .toList(),
    );
    return value;
  }

  @override
  Future<Model<List<String>?>> getHairEditorImagesList({required part}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{r'part': part};
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<List<String>>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v1/HairEditTool/getHairStickerList',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<List<String>>.fromJson(
      _result.data!,
      (json) =>
          (json as List<dynamic>).map<String>((i) => i as String).toList(),
    );
    return value;
  }

  @override
  Future<Model<List<EditorThumbnailModel>>> getEditorThumbnailImagePath({
    required gender,
    required language,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'gender': gender,
      r'language': language,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<List<EditorThumbnailModel>>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v3/HairEditTool/getEditorThumbnails',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<List<EditorThumbnailModel>>.fromJson(
      _result.data!,
      (json) => (json as List<dynamic>)
          .map<EditorThumbnailModel>(
              (i) => EditorThumbnailModel.fromJson(i as Map<String, dynamic>))
          .toList(),
    );
    return value;
  }

  @override
  Future<Model<HairEditorUploadUrlModel>> getOriginalImageUploadUrl({
    required imgName,
    required gender,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'imgName': imgName,
      r'gender': gender,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<HairEditorUploadUrlModel>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v3/HairEditTool/presignedOriginImgUploadUrl',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<HairEditorUploadUrlModel>.fromJson(
      _result.data!,
      (json) => HairEditorUploadUrlModel.fromJson(json as Map<String, dynamic>),
    );
    return value;
  }

  @override
  Future<Model<int>> requestSingleWomanHair(
      {required hairEditorWomanRequestModel}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(hairEditorWomanRequestModel.toJson());
    final _result = await _dio
        .fetch<Map<String, dynamic>>(_setStreamType<Model<int>>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/api/v3/HairEditTool/singleWoman',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<int>.fromJson(
      _result.data!,
      (json) => json as int,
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
