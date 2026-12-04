import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanlens/core/error/error.dart';

void main() {
  group('FailureMapper', () {
    test('maps AppException subtypes to corresponding Failure subtypes', () {
      expect(
        FailureMapper.fromException(
          const NetworkException('offline', code: 'NET'),
        ),
        const NetworkFailure('offline', code: 'NET'),
      );
      expect(
        FailureMapper.fromException(
          const SocketAppException(
            'refused',
            host: '192.168.1.10',
            port: 8080,
            osErrorCode: 61,
          ),
        ),
        const SocketFailure(
          'refused',
          host: '192.168.1.10',
          port: 8080,
          osErrorCode: 61,
        ),
      );
      expect(
        FailureMapper.fromException(
          const TimeoutAppException(
            'timeout',
            duration: Duration(seconds: 5),
          ),
        ),
        const TimeoutFailure(
          'timeout',
          duration: Duration(seconds: 5),
        ),
      );
      expect(
        FailureMapper.fromException(
          const TlsCertificateException('expired', host: 'example.com', port: 443),
        ),
        const TlsCertificateFailure(
          'expired',
          host: 'example.com',
          port: 443,
        ),
      );
      expect(
        FailureMapper.fromException(
          const DnsResolutionException(
            'nxdomain',
            domain: 'invalid.local',
            recordType: 'A',
          ),
        ),
        const DnsResolutionFailure(
          'nxdomain',
          domain: 'invalid.local',
          recordType: 'A',
        ),
      );
      expect(
        FailureMapper.fromException(
          const HttpAppException(
            'not found',
            statusCode: 404,
            responseBody: '{}',
          ),
        ),
        const HttpFailure(
          'not found',
          statusCode: 404,
          responseBody: '{}',
        ),
      );
      expect(
        FailureMapper.fromException(
          const ParseException('bad curl', source: 'curl -X'),
        ),
        const ParseFailure('bad curl', source: 'curl -X'),
      );
      expect(
        FailureMapper.fromException(
          const ValidationException('invalid mac', field: 'macAddress'),
        ),
        const ValidationFailure('invalid mac', field: 'macAddress'),
      );
      expect(
        FailureMapper.fromException(const StorageException('db locked')),
        const StorageFailure('db locked'),
      );
      expect(
        FailureMapper.fromException(const IsolateAppException('crashed')),
        const IsolateFailure('crashed'),
      );
      expect(
        FailureMapper.fromException(
          const PermissionException('denied', permission: 'local_network'),
        ),
        const PermissionFailure('denied', permission: 'local_network'),
      );
    });

    test('maps DioException variants accurately', () {
      final options = RequestOptions(
        path: 'https://api.example.com:8443/v1/ping',
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 15),
      );

      final connTimeout = FailureMapper.fromException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(connTimeout, isA<TimeoutFailure>());
      expect(
        (connTimeout as TimeoutFailure).duration,
        const Duration(seconds: 10),
      );

      final badCert = FailureMapper.fromException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badCertificate,
          message: 'Untrusted root',
        ),
      );
      expect(
        badCert,
        const TlsCertificateFailure(
          'Untrusted root',
          host: 'api.example.com',
          port: 8443,
          code: 'BAD_CERTIFICATE',
        ),
      );

      final badResponse = FailureMapper.fromException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 503,
            data: 'Unavailable',
          ),
          message: 'Service Unavailable',
        ),
      );
      expect(
        badResponse,
        const HttpFailure(
          'Service Unavailable',
          statusCode: 503,
          responseBody: 'Unavailable',
          code: 'BAD_RESPONSE',
        ),
      );

      final nestedSocket = FailureMapper.fromException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const SocketException('Connection refused', port: 8443),
        ),
      );
      expect(nestedSocket, isA<SocketFailure>());
      expect((nestedSocket as SocketFailure).port, 8443);
    });

    test('maps dart:io, TimeoutException, FormatException, and fallback', () {
      expect(
        FailureMapper.fromException(
          const SocketException('No route to host', port: 22),
        ),
        const SocketFailure('No route to host', port: 22),
      );
      expect(
        FailureMapper.fromException(const HandshakeException('TLS fail')),
        isA<TlsCertificateFailure>(),
      );
      expect(
        FailureMapper.fromException(
          TimeoutException('Timed out', const Duration(seconds: 3)),
        ),
        const TimeoutFailure('Timed out', duration: Duration(seconds: 3)),
      );
      expect(
        FailureMapper.fromException(const FormatException('Invalid JSON')),
        const ParseFailure('Invalid JSON'),
      );
      expect(
        FailureMapper.fromException(StateError('boom')),
        isA<UnexpectedFailure>(),
      );
    });
  });
}
