// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_remote_data_source.dart';

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers

class _ReportRemoteDataSource implements ReportRemoteDataSource {
  _ReportRemoteDataSource(
    this._dio, {
    this.baseUrl,
  });

  final Dio _dio;

  String? baseUrl;

  @override
  Future<Model<FaceReportDataModel?>> createReport(
      {required reportCreateRequest}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(reportCreateRequest.toJson());
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<FaceReportDataModel>>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/create',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<FaceReportDataModel?>.fromJson(
      _result.data!,
      (json) => json == null
          ? null
          : FaceReportDataModel.fromJson(json as Map<String, dynamic>),
    );
    return value;
  }

  @override
  Future<Model<FaceReportDataModel?>> getPreviousReport({
    required username,
    required faceAnalysisReportId,
  }) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'username': username,
      r'faceAnalysisReportId': faceAnalysisReportId,
    };
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<FaceReportDataModel>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<FaceReportDataModel?>.fromJson(
      _result.data!,
      (json) => json == null
          ? null
          : FaceReportDataModel.fromJson(json as Map<String, dynamic>),
    );
    return value;
  }

  @override
  Future<Model<List<FaceShapeReportHistoryModel>?>> getUserFaceHistory(
      {required username}) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final Map<String, dynamic>? _data = null;
    final _result = await _dio.fetch<Map<String, dynamic>>(
        _setStreamType<Model<List<FaceShapeReportHistoryModel>>>(Options(
      method: 'GET',
      headers: _headers,
      extra: _extra,
    )
            .compose(
              _dio.options,
              '/${username}',
              queryParameters: queryParameters,
              data: _data,
            )
            .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl)));
    final value = Model<List<FaceShapeReportHistoryModel>>.fromJson(
      _result.data!,
      (json) => (json as List<dynamic>)
          .map<FaceShapeReportHistoryModel>((i) =>
              FaceShapeReportHistoryModel.fromJson(i as Map<String, dynamic>))
          .toList(),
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
