import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/entities.dart';
import 'network_timing_probe.dart';
import 'timing_interceptor.dart';

/// Remote HTTP/HTTPS execution datasource for [RestClientRepository].
abstract interface class RestClientRemoteDataSource {
  Future<HttpResponseEntity> sendRequest(HttpRequestEntity request);
}

/// Dio-backed implementation of [RestClientRemoteDataSource] with detailed
/// DNS, TCP, TTFB, download, and total timing measurements.
@LazySingleton(as: RestClientRemoteDataSource)
class DioRestClientRemoteDataSource implements RestClientRemoteDataSource {
  DioRestClientRemoteDataSource(this._dio, this._timingProbe) {
    final hasInterceptor = _dio.interceptors.any((i) => i is TimingInterceptor);
    if (!hasInterceptor) {
      _dio.interceptors.add(TimingInterceptor());
    }
  }

  final Dio _dio;
  final NetworkTimingProbe _timingProbe;

  @override
  Future<HttpResponseEntity> sendRequest(HttpRequestEntity request) async {
    final targetUri = _buildTargetUri(request);
    final probeResult = await _timingProbe.probe(targetUri);

    final tracker = RequestTimingTracker(
      dnsLookupMs: probeResult.dnsLookupMs,
      tcpHandshakeMs: probeResult.tcpHandshakeMs,
    );

    final headersMap = _buildHeaders(request);
    final bodyData = _buildRequestBody(request, headersMap);

    final response = await _dio.requestUri<List<int>>(
      targetUri,
      data: bodyData,
      options: Options(
        method: request.method.label,
        headers: headersMap,
        responseType: ResponseType.bytes,
        sendTimeout: request.timeout,
        receiveTimeout: request.timeout,
        validateStatus: (_) => true,
        extra: <String, dynamic>{
          TimingInterceptor.trackerExtraKey: tracker,
        },
      ),
      onReceiveProgress: (received, _) {
        if (received > 0) {
          tracker.markFirstByte();
        }
      },
    );

    final bytes = response.data ?? const <int>[];
    final rawBody = utf8.decode(bytes, allowMalformed: true);
    final contentType = response.headers.value(Headers.contentTypeHeader);
    final formatted = _formatBody(rawBody, contentType);

    final timings = TimingInterceptor.extractTimings(response) ?? tracker.finish();

    return HttpResponseEntity(
      statusCode: response.statusCode ?? 0,
      statusMessage: response.statusMessage ?? '',
      headers: Map<String, List<String>>.unmodifiable(response.headers.map),
      rawBody: rawBody,
      prettyBody: formatted.prettyBody,
      bodyBytesLength: bytes.length,
      timings: timings,
      isJson: formatted.isJson,
    );
  }

  static Uri _buildTargetUri(HttpRequestEntity request) {
    final baseUri = Uri.parse(request.url.trim());
    final activeParams = request.queryParams.where((p) => p.isActive).toList();
    if (activeParams.isEmpty) {
      return baseUri;
    }

    final merged = <String, List<String>>{};
    baseUri.queryParametersAll.forEach((key, values) {
      merged[key] = List<String>.from(values);
    });
    for (final param in activeParams) {
      merged.putIfAbsent(param.key.trim(), () => <String>[]).add(param.value);
    }

    return baseUri.replace(
      queryParameters: merged.map(
        (key, values) => MapEntry(key, values.length == 1 ? values.first : values),
      ),
    );
  }

  static Map<String, dynamic> _buildHeaders(HttpRequestEntity request) {
    final map = <String, dynamic>{};
    for (final header in request.headers) {
      if (header.isActive) {
        map[header.key.trim()] = header.value;
      }
    }

    switch (request.auth) {
      case NoAuth():
        break;
      case BearerAuth(:final token):
        if (token.isNotEmpty) {
          map['Authorization'] = 'Bearer $token';
        }
      case BasicAuth(:final username, :final password):
        final encoded = base64Encode(utf8.encode('$username:$password'));
        map['Authorization'] = 'Basic $encoded';
    }

    return map;
  }

  static Object? _buildRequestBody(
    HttpRequestEntity request,
    Map<String, dynamic> headers,
  ) {
    if (request.method == HttpMethod.get && request.bodyType == BodyType.none) {
      return null;
    }

    bool hasContentType() => headers.keys.any(
      (k) => k.toLowerCase() == 'content-type',
    );

    switch (request.bodyType) {
      case BodyType.none:
        return null;
      case BodyType.rawJson:
        if (!hasContentType()) {
          headers['Content-Type'] = 'application/json';
        }
        return request.bodyContent;
      case BodyType.rawText:
        if (!hasContentType()) {
          headers['Content-Type'] = 'text/plain; charset=utf-8';
        }
        return request.bodyContent;
      case BodyType.formData:
        final map = <String, dynamic>{};
        for (final field in request.formFields) {
          if (field.isActive) {
            map[field.key.trim()] = field.value;
          }
        }
        return FormData.fromMap(map);
      case BodyType.xWwwFormUrlEncoded:
        if (!hasContentType()) {
          headers['Content-Type'] = 'application/x-www-form-urlencoded';
        }
        final map = <String, String>{};
        for (final field in request.formFields) {
          if (field.isActive) {
            map[field.key.trim()] = field.value;
          }
        }
        return map;
    }
  }

  static ({String prettyBody, bool isJson}) _formatBody(
    String rawBody,
    String? contentType,
  ) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) {
      return (prettyBody: rawBody, isJson: false);
    }

    final declaresJson =
        contentType != null && contentType.toLowerCase().contains('json');
    final looksJson = trimmed.startsWith('{') || trimmed.startsWith('[');

    if (declaresJson || looksJson) {
      try {
        final decoded = jsonDecode(trimmed);
        final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
        return (prettyBody: pretty, isJson: true);
      } catch (_) {
        return (prettyBody: rawBody, isJson: false);
      }
    }

    return (prettyBody: rawBody, isJson: false);
  }
}
