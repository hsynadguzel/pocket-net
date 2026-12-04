import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Maps low-level exceptions (`AppException`, `DioException`, `dart:io` socket
/// & TLS exceptions, timeouts, format errors) into domain-safe [Failure] types.
abstract final class FailureMapper {
  static Failure fromException(Object error) {
    if (error is Failure) return error;

    if (error is AppException) {
      return switch (error) {
        NetworkException() => NetworkFailure(error.message, code: error.code),
        SocketAppException() => SocketFailure(
          error.message,
          host: error.host,
          port: error.port,
          osErrorCode: error.osErrorCode,
          code: error.code,
        ),
        TimeoutAppException() => TimeoutFailure(
          error.message,
          duration: error.duration,
          code: error.code,
        ),
        TlsCertificateException() => TlsCertificateFailure(
          error.message,
          host: error.host,
          port: error.port,
          code: error.code,
        ),
        DnsResolutionException() => DnsResolutionFailure(
          error.message,
          domain: error.domain,
          recordType: error.recordType,
          code: error.code,
        ),
        HttpAppException() => HttpFailure(
          error.message,
          statusCode: error.statusCode,
          responseBody: error.responseBody,
          code: error.code,
        ),
        ParseException() => ParseFailure(
          error.message,
          source: error.source,
          code: error.code,
        ),
        ValidationException() => ValidationFailure(
          error.message,
          field: error.field,
          code: error.code,
        ),
        StorageException() => StorageFailure(error.message, code: error.code),
        IsolateAppException() => IsolateFailure(
          error.message,
          code: error.code,
        ),
        PermissionException() => PermissionFailure(
          error.message,
          permission: error.permission,
          code: error.code,
        ),
      };
    }

    if (error is DioException) {
      return _fromDioException(error);
    }

    if (error is HandshakeException || error is CertificateException) {
      return TlsCertificateFailure(error.toString());
    }

    if (error is TlsException) {
      return TlsCertificateFailure(error.message);
    }

    if (error is SocketException) {
      return SocketFailure(
        error.message,
        host: error.address?.address,
        port: error.port,
        osErrorCode: error.osError?.errorCode,
      );
    }

    if (error is TimeoutException) {
      return TimeoutFailure(
        error.message ?? 'Operation timed out',
        duration: error.duration,
      );
    }

    if (error is FormatException) {
      return ParseFailure(
        error.message,
        source: error.source?.toString(),
      );
    }

    return UnexpectedFailure(error.toString());
  }

  static Failure _fromDioException(DioException error) {
    final host = error.requestOptions.uri.host;
    final port = error.requestOptions.uri.hasPort
        ? error.requestOptions.uri.port
        : null;

    return switch (error.type) {
      DioExceptionType.connectionTimeout => TimeoutFailure(
        'Connection timed out for ${error.requestOptions.uri}',
        duration: error.requestOptions.connectTimeout,
        code: 'CONNECTION_TIMEOUT',
      ),
      DioExceptionType.sendTimeout => TimeoutFailure(
        'Send timed out for ${error.requestOptions.uri}',
        duration: error.requestOptions.sendTimeout,
        code: 'SEND_TIMEOUT',
      ),
      DioExceptionType.receiveTimeout => TimeoutFailure(
        'Receive timed out for ${error.requestOptions.uri}',
        duration: error.requestOptions.receiveTimeout,
        code: 'RECEIVE_TIMEOUT',
      ),
      DioExceptionType.transformTimeout => TimeoutFailure(
        'Transform timed out for ${error.requestOptions.uri}',
        code: 'TRANSFORM_TIMEOUT',
      ),
      DioExceptionType.badCertificate => TlsCertificateFailure(
        error.message ?? 'SSL/TLS certificate verification failed',
        host: host.isEmpty ? null : host,
        port: port,
        code: 'BAD_CERTIFICATE',
      ),
      DioExceptionType.badResponse => HttpFailure(
        error.message ?? 'HTTP error response received',
        statusCode: error.response?.statusCode ?? 0,
        responseBody: error.response?.data?.toString(),
        code: 'BAD_RESPONSE',
      ),
      DioExceptionType.cancel => const NetworkFailure(
        'Request was cancelled',
        code: 'CANCELLED',
      ),
      DioExceptionType.connectionError => _mapConnectionError(error),
      DioExceptionType.unknown => _mapUnknownDioError(error),
    };
  }

  static Failure _mapConnectionError(DioException error) {
    final inner = error.error;
    if (inner != null && inner is! DioException) {
      return fromException(inner);
    }
    return NetworkFailure(
      error.message ?? 'Network connection error',
      code: 'CONNECTION_ERROR',
    );
  }

  static Failure _mapUnknownDioError(DioException error) {
    final inner = error.error;
    if (inner != null && inner is! DioException) {
      return fromException(inner);
    }
    return NetworkFailure(
      error.message ?? 'Unknown network error',
      code: 'UNKNOWN_NETWORK_ERROR',
    );
  }
}
