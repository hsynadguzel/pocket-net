import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/exceptions.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/rest_client/data/datasources/rest_client_local_datasource.dart';
import 'package:lanlens/features/rest_client/data/datasources/rest_client_remote_datasource.dart';
import 'package:lanlens/features/rest_client/data/repositories/rest_client_repository_impl.dart';
import 'package:lanlens/features/rest_client/domain/entities/entities.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemoteDataSource extends Mock
    implements RestClientRemoteDataSource {}

class _MockLocalDataSource extends Mock implements RestClientLocalDataSource {}

void main() {
  late _MockRemoteDataSource remote;
  late _MockLocalDataSource local;
  late RestClientRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const HttpRequestEntity(id: 'fallback'));
  });

  setUp(() {
    remote = _MockRemoteDataSource();
    local = _MockLocalDataSource();
    repository = RestClientRepositoryImpl(remote, local);
  });

  group('RestClientRepositoryImpl', () {
    const sampleRequest = HttpRequestEntity(
      id: 'req-1',
      url: 'https://api.example.com/ping',
    );

    test('returns Right(HttpResponseEntity) when remote succeeds', () async {
      const response = HttpResponseEntity(
        statusCode: 200,
        statusMessage: 'OK',
        headers: {},
        rawBody: 'pong',
        prettyBody: 'pong',
        bodyBytesLength: 4,
        timings: RequestTimings(totalMs: 25),
        isJson: false,
      );

      when(() => remote.sendRequest(sampleRequest)).thenAnswer(
        (_) async => response,
      );

      final result = await repository.sendRequest(sampleRequest);
      expect(result, const Right<Failure, HttpResponseEntity>(response));
    });

    test('maps DioException timeout and SocketException to Failures', () async {
      when(() => remote.sendRequest(sampleRequest)).thenThrow(
        DioException(
          requestOptions: RequestOptions(
            path: sampleRequest.url,
            connectTimeout: const Duration(seconds: 5),
          ),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final timeoutResult = await repository.sendRequest(sampleRequest);
      expect(timeoutResult.isLeft(), isTrue);
      timeoutResult.match(
        (failure) => expect(failure, isA<TimeoutFailure>()),
        (_) => fail('Expected Left'),
      );

      when(() => remote.sendRequest(sampleRequest)).thenThrow(
        const SocketException('Connection refused', port: 443),
      );

      final socketResult = await repository.sendRequest(sampleRequest);
      expect(socketResult.isLeft(), isTrue);
      socketResult.match(
        (failure) => expect(failure, isA<SocketFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('maps StorageException from local datasource to StorageFailure', () async {
      when(() => local.getSavedRequests()).thenThrow(
        const StorageException('SQLite locked'),
      );

      final result = await repository.getSavedRequests();
      expect(result.isLeft(), isTrue);
      result.match(
        (failure) => expect(failure, const StorageFailure('SQLite locked')),
        (_) => fail('Expected Left'),
      );
    });
  });
}
