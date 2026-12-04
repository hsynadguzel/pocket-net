import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/rest_client/domain/entities/entities.dart';
import 'package:lanlens/features/rest_client/domain/repositories/rest_client_repository.dart';
import 'package:lanlens/features/rest_client/domain/usecases/send_http_request_usecase.dart';
import 'package:mocktail/mocktail.dart';

class _MockRestClientRepository extends Mock
    implements RestClientRepository {}

void main() {
  late _MockRestClientRepository mockRepository;
  late SendHttpRequestUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const HttpRequestEntity(id: 'fallback'));
  });

  setUp(() {
    mockRepository = _MockRestClientRepository();
    useCase = SendHttpRequestUseCase(mockRepository);
  });

  group('SendHttpRequestUseCase', () {
    test('returns ValidationFailure when URL is empty', () async {
      final result = await useCase(const HttpRequestEntity(id: '1', url: '  '));

      expect(result.isLeft(), isTrue);
      result.match(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
      verifyNever(() => mockRepository.sendRequest(any()));
    });

    test('returns ValidationFailure when JSON body is malformed', () async {
      final result = await useCase(
        const HttpRequestEntity(
          id: '1',
          method: HttpMethod.post,
          url: 'https://api.example.com/items',
          bodyType: BodyType.rawJson,
          bodyContent: '{invalid_json',
        ),
      );

      expect(result.isLeft(), isTrue);
      result.match(
        (failure) {
          expect(failure, isA<ValidationFailure>());
          expect(failure.code, 'INVALID_JSON');
        },
        (_) => fail('Expected Left'),
      );
      verifyNever(() => mockRepository.sendRequest(any()));
    });

    test('normalizes missing scheme to https and delegates to repository', () async {
      const response = HttpResponseEntity(
        statusCode: 200,
        statusMessage: 'OK',
        headers: {},
        rawBody: '{"ok":true}',
        prettyBody: '{\n  "ok": true\n}',
        bodyBytesLength: 11,
        timings: RequestTimings(totalMs: 42),
        isJson: true,
      );

      when(() => mockRepository.sendRequest(any())).thenAnswer(
        (_) async => const Right<Failure, HttpResponseEntity>(response),
      );

      final result = await useCase(
        const HttpRequestEntity(id: '1', url: 'api.example.com/health'),
      );

      expect(result, const Right<Failure, HttpResponseEntity>(response));
      final captured = verify(
        () => mockRepository.sendRequest(captureAny()),
      ).captured;
      expect(
        (captured.single as HttpRequestEntity).url,
        'https://api.example.com/health',
      );
    });
  });
}
