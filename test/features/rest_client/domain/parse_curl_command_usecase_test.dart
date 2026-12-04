import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/rest_client/domain/entities/entities.dart';
import 'package:lanlens/features/rest_client/domain/usecases/parse_curl_command_usecase.dart';

void main() {
  const useCase = ParseCurlCommandUseCase();

  group('ParseCurlCommandUseCase', () {
    test('parses simple GET URL and extracts query parameters', () {
      final result = useCase(
        'curl https://api.github.com/search/repositories?q=flutter&sort=stars',
        requestId: 'req-1',
      );

      expect(result.isRight(), isTrue);
      final req = result.getRight().toNullable()!;
      expect(req.id, 'req-1');
      expect(req.method, HttpMethod.get);
      expect(req.url, 'https://api.github.com/search/repositories');
      expect(req.queryParams.length, 2);
      expect(req.queryParams[0].key, 'q');
      expect(req.queryParams[0].value, 'flutter');
      expect(req.queryParams[1].key, 'sort');
      expect(req.queryParams[1].value, 'stars');
    });

    test('parses multiline POST with Bearer auth, headers, and JSON body', () {
      const raw = r'''
$ curl -X POST https://api.pocketnet.dev/v1/nodes \
  -H 'Accept: application/json' \
  -H 'Authorization: Bearer secret_token_123' \
  -d '{"name":"core-router","port":443}'
''';

      final result = useCase(raw, requestId: 'req-2');
      expect(result.isRight(), isTrue);

      final req = result.getRight().toNullable()!;
      expect(req.method, HttpMethod.post);
      expect(req.url, 'https://api.pocketnet.dev/v1/nodes');
      expect(req.auth, const BearerAuth(token: 'secret_token_123'));
      expect(req.headers.length, 1);
      expect(req.headers.first.key, 'Accept');
      expect(req.headers.first.value, 'application/json');
      expect(req.bodyType, BodyType.rawJson);
      expect(req.bodyContent, contains('"name": "core-router"'));
      expect(req.bodyContent, contains('"port": 443'));
    });

    test('parses -u Basic Auth and -F Form-Data fields', () {
      final result = useCase(
        'curl -u admin:hunter2 -F "env=prod" -F "debug=false" https://ci.local/deploy',
      );

      expect(result.isRight(), isTrue);
      final req = result.getRight().toNullable()!;
      expect(req.method, HttpMethod.post);
      expect(req.auth, const BasicAuth(username: 'admin', password: 'hunter2'));
      expect(req.bodyType, BodyType.formData);
      expect(req.formFields.length, 2);
      expect(req.formFields[0].key, 'env');
      expect(req.formFields[0].value, 'prod');
    });

    test('parses -G flag by converting -d params into queryParams', () {
      final result = useCase(
        'curl -G https://api.example.com/logs -d "level=error" -d "limit=50"',
      );

      expect(result.isRight(), isTrue);
      final req = result.getRight().toNullable()!;
      expect(req.method, HttpMethod.get);
      expect(req.bodyType, BodyType.none);
      expect(req.queryParams.map((e) => '${e.key}=${e.value}').toList(), [
        'level=error',
        'limit=50',
      ]);
    });

    test('returns Left(ParseFailure) for empty or non-curl inputs', () {
      expect(useCase('   '), isA<Left<Failure, HttpRequestEntity>>());
      expect(
        useCase('wget https://example.com'),
        isA<Left<Failure, HttpRequestEntity>>(),
      );
      expect(
        useCase('curl -X POST'),
        isA<Left<Failure, HttpRequestEntity>>(),
      );
    });
  });
}
